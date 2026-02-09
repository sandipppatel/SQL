CREATE PROCEDURE [Usp_GetAll_ClientContractTypeDocumentByClient]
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

		SELECT  
		DISTINCT DM.DocumentID
				,DM.DocumentName
				,DocumentRequiredOnContract=STUFF((
											SELECT ','+ CTM.ContractTypeText 
											FROM ClientContractTypeDocument CF WITH(NOLOCK)
												INNER JOIN ContractTypeMaster CTM WITH (NOLOCK) 
												ON CTM.ContractTypeID=CF.ContractTypeID
												INNER JOIN ClientDocumentOnContract CDF WITH(NOLOCK) 
												ON CDF.ClientContractTypeDocumentID=CF.ClientContractTypeDocumentID
											WHERE CDF.DocumentID=CD.DocumentID 
											AND CF.ClientID=CCD.ClientID 
											AND CDF.IsOptional=0
											FOR XML PATH('')), 1, 1, '') 
				,DocumentOptionalOnContract=STUFF((
											SELECT ','+ CTM.ContractTypeText 
											FROM ClientContractTypeDocument CF WITH(NOLOCK)
												INNER JOIN ContractTypeMaster CTM WITH (NOLOCK) 
												ON CTM.ContractTypeID=CF.ContractTypeID
												INNER JOIN ClientDocumentOnContract CDF WITH(NOLOCK) 
												ON CDF.ClientContractTypeDocumentID=CF.ClientContractTypeDocumentID
											WHERE CDF.DocumentID=CD.DocumentID 
											AND CF.ClientID=CCD.ClientID 
											AND CDF.IsOptional=1
											FOR XML PATH('')), 1, 1, '') 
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

