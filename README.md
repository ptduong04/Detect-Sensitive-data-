# Lab: Detect sensitive data in S3 and send notifications with Amazon Macie

Muc tieu lab:

- Tao S3 bucket rieng cho lab va upload sample file co du lieu nhay cam gia.
- Bat Amazon Macie va tao sensitive data discovery job de scan S3 bucket.
- Tao SNS topic gui email.
- Tao EventBridge rule bat Macie findings va publish sang SNS.
- Thu thap evidence theo file `evidence/EVIDENCE.md`.

> Luu y chi phi: Macie co the phat sinh phi, dac biet sensitive data discovery job. Hay xoa tai nguyen sau lab theo muc Cleanup.

## Cau truc file

- `templates/macie-s3-sns-eventbridge.yaml`: CloudFormation tao S3 bucket, SNS topic, SNS email subscription va EventBridge rule.
- `sample-data/`: sample file gia de upload len S3 cho Macie scan.
- `scripts/01-deploy-core.ps1`: deploy CloudFormation stack.
- `scripts/02-upload-samples.ps1`: upload sample data len bucket trong stack.
- `scripts/03-enable-macie-and-create-job.ps1`: bat Macie va tao one-time classification job.
- `scripts/04-cleanup.ps1`: xoa S3 object va CloudFormation stack sau lab.
- `evidence/EVIDENCE.md`: bao cao evidence hoan chinh.
- `asset/`: anh evidence dung trong bao cao.

## Prerequisites

Can co:

- AWS account co quyen tao S3, SNS, EventBridge, CloudFormation va dung Amazon Macie.
- IAM permission toi thieu nen gom `AmazonMacieFullAccess` cho Macie va quyen tao/xoa resource lab.
- AWS CLI v2 da cau hinh credentials.
- Email that de confirm SNS subscription.
- Chon cung mot AWS Region cho S3, Macie, SNS va EventBridge. De de lam lab, dung `us-east-1` hoac `ap-southeast-1` neu account cua ban da enable Region do.

Kiem tra nhanh:

```powershell
aws --version
aws sts get-caller-identity
```

Neu AWS CLI chi dang co credentials trong terminal hien tai, chay lenh sau trong terminal do de luu vao named profile `codex-lab` ma khong in secret ra chat:

```powershell
powershell -ExecutionPolicy Bypass -File .\scripts\00-save-current-aws-credentials.ps1 -Profile codex-lab -Region us-east-1
```

Neu Codex khong doc duoc profile trong user home, luu tam credentials vao workspace-local files:

```powershell
powershell -ExecutionPolicy Bypass -File .\scripts\00-save-current-aws-credentials.ps1 -Profile codex-lab -Region us-east-1 -WorkspaceLocal
```

## Cach lam nhanh bang script

Mo PowerShell tai thu muc repo `D:\Detect_Sensitive`.

1. Deploy resource core:

```powershell
powershell -ExecutionPolicy Bypass -File .\scripts\01-deploy-core.ps1 -Region us-east-1 -EmailAddress your-email@example.com
```

Neu muon tu dat bucket name:

```powershell
powershell -ExecutionPolicy Bypass -File .\scripts\01-deploy-core.ps1 -Region us-east-1 -EmailAddress your-email@example.com -LabBucketName detect-sensitive-lab-123456789012
```

Neu dung AWS named profile, them `-Profile ten-profile` vao cac lenh script, vi du:

```powershell
powershell -ExecutionPolicy Bypass -File .\scripts\01-deploy-core.ps1 -Region us-east-1 -EmailAddress your-email@example.com -Profile lab
```

Sau khi deploy, mo email va bam `Confirm subscription` cua Amazon SNS.

2. Upload sample data:

```powershell
powershell -ExecutionPolicy Bypass -File .\scripts\02-upload-samples.ps1 -Region us-east-1
```

3. Bat Macie va tao job scan mot lan:

```powershell
powershell -ExecutionPolicy Bypass -File .\scripts\03-enable-macie-and-create-job.ps1 -Region us-east-1
```

Macie job co the can vai phut den lau hon tuy kich thuoc du lieu va trang thai service. Vao Amazon Macie console -> Jobs de theo doi job status, sau do vao Findings de xem ket qua.

## Cach lam bang AWS Console

Neu giang vien yeu cau thao tac console:

1. S3
   - Tao S3 bucket rieng cho lab, bat Block Public Access.
   - Upload tat ca file trong `sample-data/`.

2. SNS
   - Tao Standard topic, vi du `detect-sensitive-macie-alerts`.
   - Tao subscription protocol `Email`, endpoint la email cua ban.
   - Vao email confirm subscription.

3. EventBridge
   - Tao rule tren default event bus.
   - Event source: AWS services.
   - AWS service: Macie.
   - Event type: Macie Finding.
   - Target: SNS topic vua tao.

4. Macie
   - Vao Amazon Macie console cung Region.
   - Chon Get started -> Enable Macie neu chua bat.
   - Tao job: Jobs -> Create job -> Select specific buckets -> chon bucket lab.
   - Scope: One-time job.
   - Managed data identifiers: Recommended.
   - Custom data identifiers: bo qua.
   - Allow lists: bo qua.
   - Name: `detect-sensitive-lab-job`.
   - Submit.

5. Findings va notification
   - Khi job hoan tat, vao Findings.
   - Loc theo bucket lab hoac type `SensitiveData`.
   - Kiem tra email SNS co thong bao tu EventBridge.

## Cleanup

Chay cleanup resource core:

```powershell
powershell -ExecutionPolicy Bypass -File .\scripts\04-cleanup.ps1 -Region us-east-1
```

Sau do vao Macie console de:

- Xoa/cancel job neu con chay.
- Neu chi dung lab va khong can Macie nua, disable Macie trong Region do de tranh chi phi theo account policy cua ban.

## Tai lieu AWS dung de doi chieu

- Amazon Macie overview va EventBridge integration: https://docs.aws.amazon.com/macie/latest/user/what-is-macie.html
- Getting started with Macie: https://docs.aws.amazon.com/macie/latest/user/getting-started.html
- Create Macie sensitive data discovery job: https://docs.aws.amazon.com/macie/latest/user/discovery-jobs-create.html
- Process Macie findings with EventBridge: https://docs.aws.amazon.com/macie/latest/user/findings-monitor-events-eventbridge.html
- SNS email subscription: https://docs.aws.amazon.com/sns/latest/dg/sns-email-notifications.html
- EventBridge target permissions: https://docs.aws.amazon.com/eventbridge/latest/userguide/eb-use-resource-based.html
