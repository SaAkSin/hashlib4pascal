{ Hashes Korean text in the ways a program does. Python gave the expected values. }
program HashLibTests;

{$APPTYPE CONSOLE}

uses
  {$IFDEF UNIX}cwstring,{$ENDIF} SysUtils, Classes, HlpIHash, HlpIHashInfo, HlpHashFactory,
  HlpConverters, HlpArgon2TypeAndVersion, HlpPBKDF_Argon2NotBuildInAdapter;

const
  Text = '아띠 스튜디오';

var
  Failures: Integer = 0;

procedure Check(const Name: string; Good: Boolean);
begin
  if Good then
    WriteLn('ok   ', Name)
  else
  begin
    WriteLn('FAIL ', Name);
    Inc(Failures);
  end;
end;

function Utf8(const S: string): TBytes;
begin
  Result := TConverters.ConvertStringToBytes(S, TEncoding.UTF8);
end;

procedure CheckHash(const Name: string; const Hash: IHash; const Expected: string);
begin
  Check(Name, SameText(Hash.ComputeString(Text, TEncoding.UTF8).ToString(), Expected));
end;

procedure CheckBytes(const Name: string; const Bytes: TBytes; const Expected: string);
begin
  Check(Name, SameText(TConverters.ConvertBytesToHexString(Bytes, False), Expected));
end;

procedure TestHashes;
begin
  CheckHash('CRC-32', THashFactory.TChecksum.TCRC.CreateCRC32_PKZIP(), 'A97B1EBE');
  CheckHash('MD5', THashFactory.TCrypto.CreateMD5(), '69e00a6d8c79a7527e041e64b6266d3d');
  CheckHash('SHA-1', THashFactory.TCrypto.CreateSHA1(),
    '42d2fa40e4dfd7329e76fa99ccb0b47053ad0fa0');
  CheckHash('SHA-256', THashFactory.TCrypto.CreateSHA2_256(),
    '18763a80b25586ba89df59c62e8b304142710b1b94e2dfa6d388f38585a3b048');
  CheckHash('SHA-512', THashFactory.TCrypto.CreateSHA2_512(),
    '3437be7a6151618a92a43d4c3eefa7fd979e0853bf9d57ad6996fa6e454259bd' +
    '20012b09ab9d78f96ab3d3e40ce2a3352f00cdce4d7161902563a944adca7e06');
  CheckHash('SHA3-256', THashFactory.TCrypto.CreateSHA3_256(),
    'c704de99bad77cb316df18bfec7112fd6a13303e01defeb4bfd79ab38f6d6078');
  CheckHash('Blake2b', THashFactory.TCrypto.CreateBlake2B_512(),
    'cc12dbe1632dcdd5d82da85df62bc5d6d9159a18b4244099f2eba65718b1230d' +
    '9216c3ea3c8a1cb6f76e0a5d6569fa9714f718b6139b05d0ea8714c50f7195d4');
end;

procedure TestParts;
var
  Hash, Copy: IHash;
  Whole: string;
  Stream: TMemoryStream;
  Bytes: TBytes;
  I: Integer;
begin
  Whole := '';
  for I := 1 to 20000 do
    Whole := Whole + Text;
  Bytes := Utf8(Whole);
  Hash := THashFactory.TCrypto.CreateSHA2_256();
  Whole := Hash.ComputeBytes(Bytes).ToString();
  Hash.Initialize();
  for I := 1 to 10000 do
    Hash.TransformString(Text, TEncoding.UTF8);
  Copy := Hash.Clone();
  for I := 1 to 10000 do
    Hash.TransformString(Text, TEncoding.UTF8);
  Check('text in parts', Hash.TransformFinal().ToString() = Whole);
  for I := 1 to 10000 do
    Copy.TransformString(Text, TEncoding.UTF8);
  Check('clone of a hash', Copy.TransformFinal().ToString() = Whole);
  Stream := TMemoryStream.Create;
  try
    Stream.WriteBuffer(Bytes[0], Length(Bytes));
    Stream.Position := 0;
    Check('stream', Hash.ComputeStream(Stream).ToString() = Whole);
  finally
    Stream.Free;
  end;
end;

procedure TestPasswords;
var
  Salt: TBytes;
begin
  Salt := Utf8('somesalt');
  Check('HMAC', SameText(THashFactory.THMAC.CreateHMAC(THashFactory.TCrypto.CreateSHA2_256(),
    Utf8('비밀 열쇠')).ComputeString(Text, TEncoding.UTF8).ToString(),
    'af8e65737974dadb30c8b32f00442e22382cd629929586092b8cf18da513a1a3'));
  CheckBytes('PBKDF2', TKDF.TPBKDF2_HMAC.CreatePBKDF2_HMAC(THashFactory.TCrypto.CreateSHA2_256(),
    Utf8('암호'), Salt, 1000).GetBytes(32),
    '6bc5f4fc97c78c68eae214afd5c5582811918ba4ed6dc7285dda2328fcc1b3cd');
  CheckBytes('scrypt', TKDF.TPBKDF_Scrypt.CreatePBKDF_Scrypt(Utf8('암호'), Salt, 1024, 8,
    1).GetBytes(32), 'bb97994d55547aa536a3a1b0e8ee850d222a17fa4e4a5467b4fd7e2879a44140');
  CheckBytes('Argon2id', TKDF.TPBKDF_Argon2.CreatePBKDF_Argon2(Utf8('암호'),
    TArgon2idParametersBuilder.Builder().WithVersion(TArgon2Version.Version13).WithIterations(2)
    .WithMemoryAsKB(1024).WithParallelism(1).WithSalt(Salt).Build()).GetBytes(32),
    '9b6da5424a82807418e240c66d30307f7eaa9294304d928851e2d6082c30c6a6');
end;

begin
  TestHashes;
  TestParts;
  TestPasswords;
  if Failures > 0 then
  begin
    WriteLn(Failures, ' tests failed.');
    Halt(1);
  end;
  WriteLn('All tests passed.');
end.
