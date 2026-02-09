CREATE PROCEDURE [Usp_IU_ClientContractTypeDocument]
	-- =============================================
	-- Author: HARESH KYADA
	-- Create date	: 25-Jan-16
	-- Description	: Insert or update ClientContractTypeDocument for individual 
	/*Parameters	: Exec [Usp_IU_ClientContractTypeDocument] 
*/
	-- =============================================
	@ClientContractTypeDocumentID INT = 0
	,@ContractTypeID INT = 0
	,@ClientID INT = 0
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		DECLARE @ID INT

		IF (
				@ContractTypeID <> 0
				AND @ContractTypeID IS NOT NULL
				AND @ClientID <> 0
				AND @ClientID IS NOT NULL
				)
		BEGIN
			IF (@ClientContractTypeDocumentID =0 OR
					NOT EXISTS (
						SELECT 1
						FROM ClientContractTypeDocument WITH (NOLOCK)
						WHERE ClientContractTypeDocumentID = @ClientContractTypeDocumentID
						)
					)
			BEGIN
				INSERT INTO [dbo].ClientContractTypeDocument (
					ContractTypeID
					,ClientID
					)
				VALUES (
					@ContractTypeID
					,@ClientID
					)

				SET @ID = IDENT_CURRENT('ClientContractTypeDocument')
			END
			ELSE
			BEGIN
				UPDATE [dbo].ClientContractTypeDocument
				SET ContractTypeID = @ContractTypeID
					,ClientID = @ClientID
				WHERE ClientContractTypeDocumentID = @ClientContractTypeDocumentID

				SET @ID = @ClientContractTypeDocumentID
			END
		END

		SELECT @ID
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

