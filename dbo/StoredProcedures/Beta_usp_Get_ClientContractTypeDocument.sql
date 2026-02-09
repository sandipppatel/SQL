

CREATE PROCEDURE [Beta_usp_Get_ClientContractTypeDocument]
-- =============================================
	-- Author		: Haresh Kyada
	-- Create date	: 09/29/2017
	-- Description	: Get All Record of dbo.ClientContractTypeDocument
	--Parameters	: Exec [usp_Get_ClientContractTypeDocument] 
-- =============================================
	@CompanyID tinyint=0
	,@ClientID INT = 0	
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

			SELECT CTM.ContractTypeID,CTM.ContractTypeText 
				FROM ContractTypeMaster CTM WITH(NOLOCK)
				WHERE CTM.CompanyID=@CompanyID
			
			SELECT DM.DocumentID,DM.DocumentName 
				FROM DocumentMaster DM WITH(NOLOCK)
					WHERE DM.CompanyID=@CompanyID
			
			SELECT CDOC.DocumentID,CDOC.IsOptional,CDOC.IsClearance,cdoc.ClientContractTypeDocumentID,cctd.ContractTypeID
			FROM ClientDocumentOnContract CDOC WITH (NOLOCK)				
				INNER JOIN ClientContractTypeDocument CCTD WITH (NOLOCK)
					ON cctd.ClientContractTypeDocumentID=cdoc.ClientContractTypeDocumentID
			WHERE CCTD.CompanyID=@CompanyID AND ClientID=@ClientID
		OPTION (RECOMPILE);
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

