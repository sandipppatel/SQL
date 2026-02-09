
CREATE PROCEDURE [Beta_usp_Approve_Hired_Candidate_Documents]
-- =============================================
-- Author		: HARESH KYADA
-- Create date	: 01/31/2019
-- Description	: APPROVED ClientHiringDocument for individual 
-- Parameters	: Exec [Beta_usp_Approve_Hired_Candidate_Documents] @ClientHiringDocumentID=0

--Updated By : Sweta Rana
-- Update Date : 22-11-2019
-- Desc :Add  FinalAuditCompleteDate & FinalAuditBy Paremeters for Update When IsDocumentVerified=1
-- =============================================
@ClientHiringDocumentID INT = 0
,@ClientDocumentOnContractID INT=NULL
,@EmploymentOATXNID INT=0
,@IsDocumentVerified BIT=0
,@UserID INT=0
,@CompanyID TINYINT=0
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;
		DECLARE @ID INT
		IF Exists(Select 1 FROM ClientHiringDocument WITH(NOLOCK)
			WHERE ClientHiringDocumentID = @ClientHiringDocumentID AND CompanyID=@CompanyID)
			BEGIN
				IF @ClientDocumentOnContractID=0
					BEGIN
						SET @ClientDocumentOnContractID=NULL
					END
				IF @IsDocumentVerified=1
					Begin
						UPDATE  ClientHiringDocument
							SET IsDocumentVerified=@IsDocumentVerified							
							,ModifiedBy=@UserID
							,FinalAuditCompleteDate=GETDATE()
							,FinalAuditBy=@UserID
						WHERE ClientHiringDocumentID = @ClientHiringDocumentID
						AND CompanyID=@CompanyID
					END		
				ELSE
					UPDATE  ClientHiringDocument
						SET IsDocumentVerified=@IsDocumentVerified
						,ClientDocumentOnContractID=@ClientDocumentOnContractID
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

