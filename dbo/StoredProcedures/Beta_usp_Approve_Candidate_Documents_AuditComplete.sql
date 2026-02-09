
CREATE PROCEDURE [Beta_usp_Approve_Candidate_Documents_AuditComplete]
-- =============================================
-- Author		: HARESH KYADA
-- Create date	: 07/05/2019
-- Description	: APPROVED ClientHiringDocument for Audit Complete 
-- Parameters	: Exec [Beta_usp_Approve_Candidate_Documents_AuditComplete] @ClientHiringDocumentID=0

-- Update BY : Sweta Rana
-- Update Date : 22-11-2019
-- Desc : Add InternalAuditCompleteDate  and InternalAuditBy.The change was done for KPI for Rangam Cares
-- =============================================
@ClientHiringDocumentID INT = 0
,@EmploymentOATXNID INT=0
,@IsAuditComplete BIT=0
,@UserID INT=0
,@CompanyID TINYINT=0
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;
		DECLARE @ID INT
		IF Exists(SELECT 1 FROM ClientHiringDocument WITH(NOLOCK)
			WHERE ClientHiringDocumentID = @ClientHiringDocumentID AND CompanyID=@CompanyID)
			BEGIN
				UPDATE  ClientHiringDocument
				SET IsAuditComplete	=@IsAuditComplete
					,InternalAuditCompleteDate=GETDATE()
					,InternalAuditBy=@UserID						
					,ModifiedBy=@UserID
				WHERE ClientHiringDocumentID = @ClientHiringDocumentID
				AND CompanyID=@CompanyID										
			END
		EXEC Beta_usp_GetAll_Hired_Candidate_Documents @EmploymentOATXNID,@CompanyID
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling		
	END CATCH;
END

GO

