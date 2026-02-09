CREATE PROCEDURE [Usp_IU_ClientDocumentOnContract]
	-- =============================================
	-- Author: HARESH KYADA
	-- Create date	: 25-Jan-16
	-- Description	: Insert or update ClientDocumentOnContract for individual 
	/*Parameters	: Exec [Usp_IU_ClientDocumentOnContract] 
*/
	-- =============================================
	@ClientDocumentOnContractID INT = 0
	,@ClientContractTypeDocumentID INT = 0
	,@DocumentID INT = 0
	,@IsOptional BIT = 0
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		DECLARE @ID INT

		IF (
				@ClientContractTypeDocumentID <> 0
				AND @ClientContractTypeDocumentID IS NOT NULL
				AND @DocumentID <> 0
				AND @DocumentID IS NOT NULL
				)
		BEGIN
			IF (@ClientDocumentOnContractID=0 OR 
					NOT EXISTS (
						SELECT 1
						FROM ClientDocumentOnContract WITH (NOLOCK)
						WHERE ClientDocumentOnContractID = @ClientDocumentOnContractID
						)
					)
			BEGIN
				INSERT INTO [dbo].ClientDocumentOnContract (
					ClientContractTypeDocumentID
					,DocumentID
					,IsOptional
					)
				VALUES (
					@ClientContractTypeDocumentID
					,@DocumentID
					,@IsOptional
					)

				SET @ID = IDENT_CURRENT('ClientDocumentOnContract')
			END
			ELSE
			BEGIN
				UPDATE [dbo].ClientDocumentOnContract
				SET ClientContractTypeDocumentID = @ClientContractTypeDocumentID
					,DocumentID = @DocumentID
					,IsOptional = @IsOptional
				WHERE ClientDocumentOnContractID = @ClientDocumentOnContractID

				SET @ID = @ClientDocumentOnContractID
			END
		END

		SELECT @ID
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

