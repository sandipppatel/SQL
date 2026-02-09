

CREATE PROCEDURE [Usp_Daily_SPStatistics] 
/*
	Author		:	Shailesh Desai
	Update date	:	19-Jun-2018
	Description	:	Get Daily Statistics Report of SourcePros ...................
 	Parameters	:	Exec [Usp_Daily_SPStatistics] N'2017-06-01'
*/
--Declare	 
	@StartDate DATETIME = NULL -- '2016-01-01 00:00:00.000'	
AS       
BEGIN          
	BEGIN          
	BEGIN TRY
		--SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED
		SET NOCOUNT ON
		
		
		IF (@StartDate IS NULL)
			BEGIN
				SET @StartDate = DATEADD(dd, 0, DATEDIFF(dd, 0, GETDATE()))
			END		
		
		
			Select Count(*) AS CRA from EmailReceiveFromSvcMaster WITH(NOLOCK)
			Where EmailSubject LIKE '%CANDIDATE REPRESENTATION AGREEMENT FORM%'
			AND CAST(EmailActualDate AS DATE) = CAST(@StartDate AS DATE)

			Select Count(*) AS TalonCRA from EmailReceiveFromSvcMaster WITH(NOLOCK)
			Where --EmailSubject LIKE '%CANDIDATE REPRESENTATION AGREEMENT FORM%'
			--AND 
			CAST(EmailActualDate AS DATE) = CAST(@StartDate AS DATE)
			AND EmailBody LIKE '%talon%'

			Select Count(*) AS Undeliverable from EmailReceiveFromSvcMaster WITH(NOLOCK)
			Where EmailSubject LIKE '%Undeliverable%'
			AND CAST(EmailActualDate AS DATE) = CAST(@StartDate AS DATE)
			AND EmailFrom NOT LIKE '%rangam.com%'

			Select Count(*) AS 'Delivery Delay' from EmailReceiveFromSvcMaster WITH(NOLOCK)
			Where EmailSubject LIKE '%Delivery delay%'
			AND CAST(EmailActualDate AS DATE) = CAST(@StartDate AS DATE)

			--Select * from ErrorService
			--Where CAST(CreateDate AS DATE) = CAST('2018-05-29' AS DATE)

			Select count(*) AS 'Apply' from EmailReceiveFromSvcMaster WITH(NOLOCK)
			Where EmailSubject LIKE '%apply%'
			AND CAST(EmailActualDate AS DATE) = CAST(@StartDate AS DATE)

			Select Count(*) AS 'Career WithOut Register' from EmailToCandidate WITH(NOLOCK)
			Where EmailSubject LIKE '%Thank you for your application%'
			AND CAST(EmailSentDate AS DATE) = CAST(@StartDate AS DATE)


			Select Count(*) AS 'Career With Register' from EmailToCandidate WITH(NOLOCK)
			Where EmailSubject LIKE '%Thank you for registering with Rangam%'
			AND CAST(EmailSentDate AS DATE) = CAST(@StartDate AS DATE)

			Select Count(*) AS 'Glassdoor Profile' from EmailReceiveFromSvcMaster WITH(NOLOCK)
			Where EmailFrom Like '%glass%'
			AND CAST(EmailActualDate AS DATE) = CAST(@StartDate AS DATE)


			--Select * from CandidateMaster Where CandidateID =1379978 -- 1328731 --1380270


			Select Count(*) AS ErrorHandling from ErrorHandling  WITH(NOLOCK)
			Where CAST(Time_Stamp AS DATE) = CAST(@StartDate AS DATE)


			Select Count(*) AS 'Timeout Expired Error' from Errors WITH(NOLOCK)
			Where CAST(ErrorDateTime AS DATE) = CAST(@StartDate AS DATE)
			AND ErrorMessage Like '%Timeout expired%'
			--order by errorid desc


			Select Count(*) AS 'Profile Creation From Service' 
			from EmailReceiveFromSvcMaster erm With(nolock) 
			Inner Join ProfileCreationFromEmailRcvSvr pcr WITH(NOLOCK)
			ON erm.EmailReceiveFromSvcID = pcr.EmailReceiveFromSvcID
			Where CAST(EmailActualDate AS DATE) = CAST(@StartDate AS DATE)
			AND pcr.IsProfileCreated = 1

			Select Count(*) AS 'Anish Mail Sent' from EmailToCandidate WITH(NOLOCK)
			Where FromEmailID = 30
			AND CAST(EmailSentDate AS DATE) = CAST(@StartDate AS DATE)

			Select Count(*) AS 'Anish Total Mail Sent' from EmailToCandidate ET With(Nolock)
			Inner Join EmailToCandidateTxn ETX With(Nolock)
			ON ETX.EmailToCandidateID = ET.EmailToCandidateID
			Where FromEmailID = 30
			AND CAST(EmailSentDate AS DATE) = CAST(@StartDate AS DATE)



			--DECLARE @DT1 DATETIME = '2018-06-18 00:00:00'  
			--,  @DT2 DATETIME = '2018-06-18 23:59:00' 
			-------------------------------------------------------------Final SQL Query ----------------------------------
			SELECT @StartDate as [DATE],( 
			Select Count(1) as TotalSentEmails ---RM.RequirementCode, EC.EmailSubject, EC.EmailSentDate, CM.CandidateName, CM.Email, EmailReadDate 
			from EmailToCandidateTxn ECT WITH(NOLOCK) 
						  INNER JOIN EmailToCandidate  EC  WITH(NOLOCK)  on ECT.EmailToCandidateID = EC.EmailToCandidateID
						  Left Outer Join RequirementMaster RM WITH(NOLOCK) on RM.RequirementID = EC.RequirementID
						  Left JOIN  EmailToCandidateReadFlag ECR WITH(NOLOCK) ON ECT.EmailToCandidateTxnID = ECR.EmailToCandidateTxnID
						  Left Outer Join vw_CandidateBasicDetail CM WITH(NOLOCK) on CM.CandidateID = ECT.CandidateID
			where CAST(EmailSentDate  as DATE) between CAST(@StartDate AS DATE) and CAST(@StartDate AS DATE) -- and EC.EmailSentTypeID = 2
			--and ECR.EmailReadDate is not null
			--Order by EmailReadDate desc
			) TotalSentEmails,
			-------------------------------------------------------------Final SQL Query ----------------------------------
			(Select Count(1) as TotalReadEmails  ---RM.RequirementCode, EC.EmailSubject, EC.EmailSentDate, CM.CandidateName, CM.Email, EmailReadDate 
			from EmailToCandidateTxn ECT WITH(NOLOCK) 
						  INNER JOIN EmailToCandidate  EC  WITH(NOLOCK)  on ECT.EmailToCandidateID = EC.EmailToCandidateID
						  Left Outer Join RequirementMaster RM WITH(NOLOCK) on RM.RequirementID = EC.RequirementID
						  Left JOIN  EmailToCandidateReadFlag ECR WITH(NOLOCK) ON ECT.EmailToCandidateTxnID = ECR.EmailToCandidateTxnID
						  Left Outer Join vw_CandidateBasicDetail CM WITH(NOLOCK) on CM.CandidateID = ECT.CandidateID
			where CAST(EmailSentDate  as DATE) between CAST(@StartDate AS DATE) and CAST(@StartDate AS DATE) -- and EC.EmailSentTypeID = 2
			--and CAST(ECR.EmailReadDate  as DATETIME) between @DT1 and @DT2 -- and EC.EmailSentTypeID = 2
			and ECR.EmailReadDate is not null
			--Order by EmailReadDate desc
			)TotalReadEmails						
				
		
		SET NOCOUNT OFF
	END TRY       
	BEGIN CATCH
			EXEC uspErrorHandling
	END CATCH;
END
	
	
	
END

GO

