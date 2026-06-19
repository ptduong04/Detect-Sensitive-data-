# Báo cáo Evidence - Detect sensitive data in Amazon S3 bằng Amazon Macie
Họ và tên : Phạm Tùng Dương
StuID: XB-DN26-105
## 1. Thông tin lab

- **Tên lab:** Detect sensitive data in Amazon S3 buckets and send notifications using Amazon Macie
- **AWS Account ID:** `507044084219`
- **IAM User:** `tduong04`
- **Region:** `us-east-1` - United States (N. Virginia)
- **CloudFormation stack:** `detect-sensitive-macie-lab`
- **S3 bucket:** `detect-sensitive-macie-lab-labbucket-b66bqim5atd8`
- **SNS topic:** `arn:aws:sns:us-east-1:507044084219:detect-sensitive-macie-alerts-detect-sensitive-macie-lab`
- **Email nhận cảnh báo:** `tungduong22112004@gmail.com`
- **Amazon Macie job:** `detect-sensitive-lab-job`
- **Macie job ID:** `87f094010be1d8cfbb76689390b2b517`
- **Macie finding ID:** `0af1e641ba5b3529d563867555d053cf`

## 2. Mục tiêu

Lab này dùng Amazon Macie để quét dữ liệu nhạy cảm trong Amazon S3, tạo finding khi phát hiện dữ liệu cá nhân, sau đó dùng Amazon EventBridge gửi finding sang Amazon SNS để nhận cảnh báo qua email.

Các thành phần đã triển khai:

- Amazon S3 bucket chứa sample data.
- Amazon Macie để tạo sensitive data discovery job.
- Amazon EventBridge rule để bắt sự kiện `Macie Finding`.
- Amazon SNS topic và email subscription để gửi cảnh báo.

## 3. Evidence 01 - Xác thực AWS CLI và tài khoản

Lệnh `aws sts get-caller-identity` được dùng để kiểm tra AWS CLI đang đăng nhập đúng tài khoản. Output cho thấy tài khoản sử dụng là `507044084219` và IAM user là `tduong04`.

![AWS identity and Region](../asset/01-aws-identity-region.png)

Kết quả:

- AWS CLI hoạt động thành công.
- Đúng AWS account cần dùng cho lab.
- Region được dùng cho lab là `us-east-1`.

## 4. Evidence 02 - CloudFormation stack đã tạo thành công

CloudFormation stack `detect-sensitive-macie-lab` được tạo ở trạng thái `CREATE_COMPLETE`. Stack này tạo các tài nguyên chính cho lab, gồm S3 bucket, SNS topic và EventBridge rule.

![CloudFormation stack complete](../asset/02-cloudformation-stack-complete.png)

Các output quan trọng:

- `LabBucketName`: `detect-sensitive-macie-lab-labbucket-b66bqim5atd8`
- `AlertTopicArn`: SNS topic dùng để gửi email cảnh báo.
- `MacieFindingsRuleName`: EventBridge rule dùng để bắt Macie finding.

## 5. Evidence 03 - SNS email subscription đã xác nhận

Email `tungduong22112004@gmail.com` đã xác nhận subscription với Amazon SNS. Việc xác nhận này là bắt buộc để SNS có thể gửi email cảnh báo khi nhận event từ EventBridge.

![SNS subscription confirmed](../asset/03-sns-subscription-confirmed.png)

Kết quả:

- SNS subscription đã được confirm.
- Email đã sẵn sàng nhận cảnh báo từ SNS topic.

## 6. Evidence 04 - Sample data đã được upload lên S3

Trong S3 bucket `detect-sensitive-macie-lab-labbucket-b66bqim5atd8`, thư mục `sample-data/` chứa 4 file sample để Macie phân tích.

![S3 sample objects](../asset/04-s3-sample-objects.png)

Các file đã upload:

- `application-secrets.txt`
- `customer-records.csv`
- `employee-pii.txt`
- `normal-notes.txt`

Mục đích:

- Một số file chứa dữ liệu nhạy cảm giả lập như thông tin cá nhân, số thẻ, số SSN, passport hoặc credential mẫu.
- File `normal-notes.txt` dùng làm file bình thường để so sánh với dữ liệu nhạy cảm.

## 7. Evidence 05 - Amazon Macie đã được bật

Amazon Macie đã được bật trong Region `us-east-1`. Trang Summary hiển thị bucket trong tài khoản và thống kê bảo mật dữ liệu S3.

![Macie enabled](../asset/05-macie-enabled.png)

Kết quả:

- Macie đã hoạt động trong Region lab.
- Macie nhìn thấy S3 bucket của tài khoản.
- Dashboard hiển thị thông tin data security và top finding types.

## 8. Evidence 06 - Macie discovery job đã được tạo

Macie job `detect-sensitive-lab-job` đã được tạo để quét S3 bucket lab. Job type là `One time`, nghĩa là job chạy một lần để phân tích dữ liệu hiện có trong bucket.

![Macie job created](../asset/06-macie-job-created.png)

Thông tin job:

- **Job name:** `detect-sensitive-lab-job`
- **Job type:** `One time`
- **Resources:** `1`
- **Status hiển thị:** `Complete`

## 9. Evidence 07 - Macie job đã hoàn tất

Macie job `detect-sensitive-lab-job` đã hoàn tất với trạng thái `Complete`. Điều này chứng minh Macie đã phân tích xong các object trong S3 bucket.

![Macie job complete](../asset/07-macie-job-complete.png)

Kết quả:

- Job hoàn tất thành công.
- Macie đã xử lý dữ liệu trong bucket lab.
- Không ghi nhận lỗi khi job chạy.

## 10. Evidence 08 - Macie finding đã được tạo

Sau khi job hoàn tất, Macie tạo finding loại `SensitiveData:S3Object/Personal`. Finding có severity `High` và resource affected là object `sample-data/employee-pii.txt` trong S3 bucket lab.

![Macie findings list](../asset/08-macie-findings-list.png)

Thông tin finding:

- **Finding type:** `SensitiveData:S3Object/Personal`
- **Severity:** `High`
- **Resource affected:** `detect-sensitive-macie-lab-labbucket-b66bqim5atd8/sample-data/employee-pii.txt`

## 11. Evidence 09 - Chi tiết Macie finding

Chi tiết finding cho thấy Macie phát hiện dữ liệu cá nhân trong file `employee-pii.txt`. Finding được tạo bởi sensitive data discovery job và có trạng thái job là `COMPLETE`.

![Macie finding detail](../asset/09-macie-finding-detail.png)

Các thông tin quan trọng:

- **Finding ID:** `0af1e641ba5b3529d563867555d053cf`
- **Severity:** `High`
- **Region:** `us-east-1`
- **Account ID:** `507044084219`
- **Resource:** `detect-sensitive-macie-lab-labbucket-b66bqim5atd8/sample-data/employee-pii.txt`
- **Origin type:** `SENSITIVE_DATA_DISCOVERY_JOB`
- **Job ID:** `87f094010be1d8cfbb76689390b2b517`
- **Sensitive data total count:** `3`

Loại dữ liệu nhạy cảm được phát hiện:

- USA driver's license
- USA passport number
- USA social security number

## 12. Evidence 10 - Email alert từ SNS/EventBridge

Email cảnh báo đã được gửi tới Gmail thông qua SNS. Nội dung email cho thấy EventBridge đã bắt được Macie finding và gửi sang SNS topic.

![SNS email alert](../asset/10-sns-email-alert.png)

Nội dung cảnh báo gồm:

- **Message:** Amazon Macie finding detected
- **Account:** `507044084219`
- **Region:** `us-east-1`
- **Type:** `SensitiveData:S3Object/Personal`
- **Severity:** `High`
- **Bucket:** `detect-sensitive-macie-lab-labbucket-b66bqim5atd8`
- **Object:** `sample-data/employee-pii.txt`

Kết quả:

- EventBridge rule đã bắt sự kiện Macie finding.
- SNS topic đã nhận event và gửi email cảnh báo thành công.
- Email alert chứng minh luồng cảnh báo end-to-end hoạt động.

## 13. Kết luận

Lab đã hoàn thành thành công. Amazon Macie đã quét S3 bucket, phát hiện dữ liệu nhạy cảm trong file `sample-data/employee-pii.txt` và tạo finding severity `High`. EventBridge rule đã bắt sự kiện `Macie Finding`, chuyển sự kiện sang SNS topic, và SNS đã gửi email cảnh báo tới địa chỉ đã xác nhận.

Chuỗi hoạt động đã được xác minh:

1. Tạo hạ tầng bằng CloudFormation.
2. Upload sample data lên Amazon S3.
3. Bật Amazon Macie.
4. Tạo và chạy Macie sensitive data discovery job.
5. Macie tạo finding cho dữ liệu nhạy cảm.
6. EventBridge nhận Macie finding event.
7. SNS gửi email alert thành công.

## 14. Ghi chú cleanup

Cleanup chưa được thực hiện trong bộ evidence này vì tài nguyên vẫn đang được giữ lại để kiểm tra và chấm lab. Sau khi chấm xong, có thể destroy tài nguyên bằng script:

```powershell
powershell -ExecutionPolicy Bypass -File .\scripts\04-cleanup.ps1 -Region us-east-1 -Profile codex-lab
```

Sau khi cleanup, có thể chụp thêm evidence cleanup nếu cần:

```text
asset/11-cleanup.png
```
