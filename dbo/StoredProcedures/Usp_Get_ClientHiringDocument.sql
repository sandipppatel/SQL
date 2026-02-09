CREATE PROCEDURE [Usp_Get_ClientHiringDocument]
	-- =============================================
	-- Author: HARESH KYADA
	-- Create date	: 18-01-2016
	-- Description	:  get ClientHiringDocument for individual 
	-- Parameters	: Exec [Usp_Get_ClientHiringDocument] @ClientHiringDocumentID=1
	-- =============================================
	@ClientHiringDocumentID INT = 0	
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;
		
				SELECT ClientHiringDocumentID
						,ClientID
						,ContractTypeID
						,IsDocumentVerified
						,HiringDocumentName
						,HiringDocument
						,HiringDocumentLabel
						,DocumentExtension
						,DocumentType
						,ClientDocumentOnContractID
						,EmploymentOATXNID
						,CreatedBy
						,ModifiedBy FROM ClientHiringDocument WITH(NOLOCK)
						
					WHERE ClientHiringDocumentID = @ClientHiringDocumentID
			
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling		
	END CATCH;
END

GO

