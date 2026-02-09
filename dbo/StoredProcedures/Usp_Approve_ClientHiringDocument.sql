
CREATE PROCEDURE [Usp_Approve_ClientHiringDocument]
	-- =============================================
	-- Author: HARESH KYADA
	-- Create date	: 18-01-2016
	-- Description	: APPROVED ClientHiringDocument for individual 
	-- Parameters	: Exec [Usp_Approve_ClientHiringDocument] @ClientHiringDocumentID=0
	-- =============================================
	@ClientHiringDocumentID INT = 0
	,@ModifiedBy INT=0
	,@ClientDocumentOnContractID INT=NULL
	,@EmploymentOATXNID INT=0
	,@IsDocumentVerified BIT=0
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;
		DECLARE @ID INT
		IF Exists(Select 1 FROM ClientHiringDocument WHERE ClientHiringDocumentID = @ClientHiringDocumentID)
			BEGIN
				IF @ClientDocumentOnContractID=0
					BEGIN
						SET @ClientDocumentOnContractID=NULL
					END
				IF @IsDocumentVerified=1
					Begin
						UPDATE  ClientHiringDocument
							SET IsDocumentVerified=@IsDocumentVerified
							--,ClientDocumentOnContractID=@ClientDocumentOnContractID
							,ModifiedBy=@ModifiedBy
						WHERE ClientHiringDocumentID = @ClientHiringDocumentID
					END		
				ELSE
					UPDATE  ClientHiringDocument
						SET IsDocumentVerified=@IsDocumentVerified
						,ClientDocumentOnContractID=@ClientDocumentOnContractID
						,ModifiedBy=@ModifiedBy
					WHERE ClientHiringDocumentID = @ClientHiringDocumentID
			END
		EXEC Usp_ClientHiringDocumentByEmployees @EmploymentOATXNID
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling		
	END CATCH;
END

GO

