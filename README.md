# HashLib4Pascal
> 아띠 스튜디오 패키지로 만든 HashLib4Pascal

해시와 체크섬, 비밀번호 저장에 쓰는 계산을 모은 유닛들입니다. SHA-2, SHA-3, Blake2, Blake3, MD5, CRC, XXHash, HMAC, PBKDF2, scrypt, Argon2 등이 있습니다. 화면이 없는 프로그램과 리눅스 서버에서도 쓸 수 있습니다.

소스는 [HashLib4Pascal](https://github.com/Xor-el/HashLib4Pascal) 4.4에서 가져왔고, 유닛은 고치지 않았습니다. HashLib4Pascal 프로젝트가 만든 공식 패키지는 아닙니다.

암호화와 전자 서명이 필요하면 이 패키지를 바탕으로 하는 [CryptoLib4Pascal](https://github.com/SaAkSin/cryptolib4pascal)을 쓰면 됩니다.

## 설치

아띠 스튜디오에서 프로젝트를 열고 **Project > Add Package...**에 `saaksin/hashlib4pascal`을 적습니다. 터미널에서는 이렇게 합니다.

```sh
arti add saaksin/hashlib4pascal
```

## 사용 예

```pascal
uses
  {$IFDEF UNIX}cwstring,{$ENDIF} SysUtils, HlpHashFactory;

// 문자열의 SHA-256
WriteLn(THashFactory.TCrypto.CreateSHA2_256().ComputeString('아띠 스튜디오', TEncoding.UTF8).ToString());
// 파일의 SHA-256
WriteLn(THashFactory.TCrypto.CreateSHA2_256().ComputeFile('자료.zip').ToString());
```

콘솔 프로그램에서 한글을 다룰 때는 맥과 리눅스에서 `cwstring`을 `uses`의 맨 앞에 넣어야 합니다.

비밀번호는 SHA-256 같은 빠른 해시로 저장하지 말고 Argon2나 scrypt로 저장하세요. 쓰는 방법은 [tests/HashLibTests.dpr](tests/HashLibTests.dpr)의 `TestPasswords`에 있습니다.

| 종류 | 만드는 곳 |
| --- | --- |
| MD5, SHA-1, SHA-2, SHA-3, Blake2, Blake3 등 | `THashFactory.TCrypto` |
| CRC, Adler-32 | `THashFactory.TChecksum` |
| XXHash, Murmur 등 빠른 해시 | `THashFactory.THash32`, `THash64`, `THash128` |
| HMAC | `THashFactory.THMAC` |
| 비밀번호에서 열쇠 만들기 | `TKDF` |

## 원본과 다른 점

`HashLib/src`의 유닛을 `src`에 그대로 넣었습니다. Delphi와 Lazarus의 프로젝트 파일(`Packages`), 원본의 시험과 성능 측정 프로그램은 넣지 않았습니다.

## 버전

버전의 앞 두 자리는 HashLib4Pascal의 버전과 같습니다. `4.4.0`에는 4.4의 소스가 들어 있습니다. 이 패키지에서만 고친 것이 있으면 마지막 자리를 올립니다.

새 버전을 가져올 때는 이렇게 합니다.

```sh
scripts/update.sh 4.4
git diff
tests/run.sh
tests/upstream.sh 4.4
```

## 시험

Free Pascal 3.2.4가 필요합니다. 모든 유닛을 아띠 스튜디오와 같은 옵션으로 컴파일하고, 한글 문자열의 해시를 Python으로 계산한 값과 비교합니다.

```sh
tests/run.sh
```

`tests/upstream.sh 4.4`는 HashLib4Pascal의 시험 1,967개를 내려받아 이 패키지의 유닛으로 실행합니다.

## 라이선스

원본과 같은 [MIT](LICENSE)입니다. 프로그램을 배포할 때 이 라이선스 글을 함께 넣어야 합니다. 저작권은 Ugochukwu Mmaduekwe에게 있습니다. 이 저장소에서 더한 스크립트와 시험도 같은 라이선스입니다.
