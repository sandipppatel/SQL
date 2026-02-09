CREATE PROCEDURE [Beta_usp_Report_EmailReadReceiptDetail]
/*
Author: kruti tur
Created On : 30-05-2022
Parameters : Exec Beta_usp_Report_EmailReadReceiptDetail   1,20,'01/01/2020','03/31/2020',0,1
DECLARE 
*/
@PageNo INT = 1
,@PageSize INT = 20
,@StartDate DATETIME =   NULL ---'2017-06-05'
,@EndDate DATETIME =  NULL --- '2017-06-10'
,@UserID INT = 0
,@CompanyID TINYINT=0

 AS
BEGIN
	BEGIN TRY		
		
		declare @cnt int = 1, @firstRecord int = 0
		SET @firstRecord = (@pageNo - 1) * @pageSize  
		
		IF (@UserID IS NULL OR @UserID = '' OR @UserID = 0)
			BEGIN
				SET	@UserID = 0;
			END
				
		IF (@StartDate IS NULL)
			BEGIN
				SET @StartDate = GETDATE();
			END
			
		IF (@EndDate IS NULL)
			BEGIN
				SET @EndDate = GETDATE();
			END

	--;WITH CTE AS
	--		(
			Select A.EmailSentDate AS [Date], A.TotalSentEmails, B.TotalReadEmails, C.TotalReceiveEmails  from 
		( 
		Select CAST(EmailSentDate  as DATE) AS EmailSentDate,Count(1) as TotalSentEmails
	from EmailToCandidateTxn ECT WITH(NOLOCK) 
              INNER JOIN EmailToCandidate  EC  WITH(NOLOCK)  on ECT.EmailToCandidateID = EC.EmailToCandidateID
              Left Outer Join RequirementMaster RM WITH(NOLOCK) on RM.RequirementID = EC.RequirementID
              Left JOIN  EmailToCandidateReadFlag ECR WITH(NOLOCK) ON ECT.EmailToCandidateTxnID = ECR.EmailToCandidateTxnID
              Left Outer Join vw_CandidateBasicDetail CM WITH(NOLOCK) on CM.CandidateID = ECT.CandidateID
where CAST(EmailSentDate  as DATETIME) between @StartDate and @EndDate
Group By CAST(EmailSentDate  as DATE)) A 
LEFT JOIN (
-------------------------------------------------------------Final SQL Query ----------------------------------
Select CAST(EmailReadDate  as DATE) AS EmailReadDate,Count(1) as TotalReadEmails
from EmailToCandidateTxn ECT WITH(NOLOCK) 
              INNER JOIN EmailToCandidate  EC  WITH(NOLOCK)  on ECT.EmailToCandidateID = EC.EmailToCandidateID
              Left Outer Join RequirementMaster RM WITH(NOLOCK) on RM.RequirementID = EC.RequirementID
              Left JOIN  EmailToCandidateReadFlag ECR WITH(NOLOCK) ON ECT.EmailToCandidateTxnID = ECR.EmailToCandidateTxnID
              Left Outer Join vw_CandidateBasicDetail CM WITH(NOLOCK) on CM.CandidateID = ECT.CandidateID
where CAST(EmailSentDate  as DATETIME) between @StartDate and @EndDate
and ECR.EmailReadDate is not null
Group By CAST(EmailReadDate  as DATE) 
) B ON A.EmailSentDate = B.EmailReadDate
LEFT JOIN 
 ( 
Select CAST(EmailReceiveDate  as DATE) AS EmailReceiveDate,Count(1) as TotalReceiveEmails
from EmailReceiveFromSvcMaster ECT WITH(NOLOCK)              
where CAST(EmailReceiveDate  as DATETIME) between @StartDate and @EndDate
Group By CAST(EmailReceiveDate  as DATE)) C
ON A.EmailSentDate = C.EmailReceiveDate
ORDER BY A.EmailSentDate

--)

				--SELECT *
				--	,COUNT(0) OVER() AS TotalCount  
				--FROM CTE
				--ORDER BY [DATE] DESC

	OFFSET @firstRecord Rows
				Fetch NEXT @PageSize Rows Only Option (recompile);
		
		SET NOCOUNT OFF
	END TRY
	BEGIN CATCH
		EXEC uspErrorHandling
	END CATCH;
END

GO

