

CREATE PROCEDURE [Beta_Usp_Career_Get_CandidateInsuranceAttachment]
-- =============================================
-- Author:		Shailesh Desai
-- Create date: 10-Feb-2021
-- Description: Get Candidate Insurance Attachment
-- Parameters	:	Exec [Beta_Usp_Career_Get_CandidateInsuranceAttachment]  1240791,10940917,938468
-- =============================================
	@CandidateID INT = 0	
	,@SelectionID INT= 0
	,@CandidatePlanTxnID INT=0
	
AS
BEGIN
	BEGIN TRY
	SET NOCOUNT ON;
		DECLARE @EnrolledYear Int 
		DECLARE @EnrolledDate Date

		SELECT @EnrolledYear=CAST(CPT.Year as int), @EnrolledDate=CAST(CPT.CreatedDate as Date) FROM CandidatePlanTxn CPT WITH(NOLOCK) 
		Where CandidatePlanTxnID=@CandidatePlanTxnID

		PRINT (@EnrolledYear)
		PRINT (@EnrolledDate)

		SELECT TOP 1 
			CandidateEnrollementConfirmationDocumentID
			,FileDocument AS FileContent
			,FileType
			,FileExtension
			,FileName
			,CandidateID
			,SelectionID
			,CreatedDate 
		FROM CandidateEnrollementConfirmationDocuments  CECD WITH(NOLOCK)
		WHERE (	@EnrolledYear <> 0 AND CandidateID = @CandidateID AND SelectionID = @SelectionID
		AND CAST(CECD.CreatedDate as date)=CAST(@EnrolledDate as date)
		AND CECD.Year=@EnrolledYear) OR (@EnrolledYear = 0 AND CandidateID = @CandidateID AND SelectionID = @SelectionID  
		AND CAST(CECD.CreatedDate as date)=CAST(@EnrolledDate as date))

		ORDER BY CECD.CreatedDate DESC
		

	END TRY       
		  BEGIN CATCH
			 EXEC dbo.uspErrorHandling 
	END CATCH;
END

GO

