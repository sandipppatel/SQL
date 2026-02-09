CREATE PROCEDURE [Usp_GetAll_DocumentMappingByClient]
	-- =============================================
	-- Author		: Haresh Kyada
	-- Create date	: 25-Jan-16
	-- Description	: Get All Record of dbo.ClientContractTypeDocument
	--Parameters	: Exec [Usp_GetAll_ClientContractTypeDocument] 
	-- =============================================
	@ClientID INT = 0	
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		SELECT ccd.ClientContractTypeDocumentID	
		   ,ContractTypeID	
		   ,ClientID	
		   ,ClientDocumentOnContractID	
		   ,IsOptional	
		   ,cd.DocumentID	
		   ,DocumentName
		FROM ClientContractTypeDocument CCD WITH (NOLOCK)
			INNER JOIN ClientDocumentOnContract CD WITH (NOLOCK)
				ON CCD.ClientContractTypeDocumentID=CD.ClientContractTypeDocumentID
			INNER JOIN DocumentMaster DM WITH (NOLOCK)
				ON DM.DocumentID=CD.DocumentID
		WHERE ClientID=@ClientID
		OPTION (RECOMPILE);
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

