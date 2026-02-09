

CREATE PROCEDURE [dbo].[Beta_usp_GetAll_OnboardingResumeAndDataFormTxn]
-- =============================================
-- Author		: Haresh Kyada
-- Create date	: 04-07-2019
-- Description	: Get All attach file on onboard resume and other file send to internal mail 
-- Parameters	: Exec [Beta_usp_IU_OnboardingResumeAndDataFormTxn]  2, 28319
-- =============================================
@SelectionID INT = 0
AS
BEGIN
	BEGIN TRY
	SET NOCOUNT ON;
		
		SELECT ETA.EmailToCandidateAttachmentID
			,ETA.EmailToCandidateID
			,ETA.AttachmentName
			,ETA.AttachedDocument
			,ETA.DocumentExtension
			,ETA.DocumentType
		FROM OnboardingResumeAndDataFormTxn oTxn WITH(NOLOCK)
		INNER JOIN EmailToCandidate ETC WITH(NOLOCK)
			ON ETC.EmailToCandidateID=oTxn.EmailToCandidateID
		INNER JOIN EmailToCandidateAttachment ETA WITH(NOLOCK)
			ON ETA.EmailToCandidateID=ETC.EmailToCandidateID
		WHERE oTxn.SelectionID=@SelectionID
			
	END TRY       
		  BEGIN CATCH
			 EXEC dbo.uspErrorHandling 
	END CATCH;
END

GO

