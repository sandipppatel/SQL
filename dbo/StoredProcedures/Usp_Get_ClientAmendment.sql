

CREATE PROCEDURE [Usp_Get_ClientAmendment]
/*

Author		: Shailesh Desai
Created On	: 09/11/2017
Description	: Client Amendment Details view
Parameters	: EXEC  [dbo].[Usp_Get_ClientAmendment]

*/	 
	@ClientAmendmentID INT =null
	
AS
BEGIN
	BEGIN TRY
		---SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED
		SET NOCOUNT ON

				SELECT [ClientAmendmentID]
					 ,[ClientID]
					 ,[AmendmentName]
					 ,[Details]
					 ,[EffectiveDate]
					 ,[RequestedBy]
					 ,[RequestedReceiveDate]					 					 				 
					 ,DocumentName = (Select top 1 DocumentName from [ClientAmendmentDocument] CAD Where CAD.ClientAmendmentID = @ClientAmendmentID)
					 ,ClientAmendmentDocumentID = (Select top 1 ClientAmendmentDocumentID from [ClientAmendmentDocument] CAD Where CAD.ClientAmendmentID = @ClientAmendmentID)			 
				  FROM [dbo].[ClientAmendment] CA WITH(NOLOCK)
				  WHERE ClientAmendmentID = @ClientAmendmentID
			 				    
 
				SELECT [ClientAmendmentDocumentID]					 
					 ,[DocumentName]
					 ,[DocumentContent]
					 ,[DocumentExtension]
					 ,[DocumentType]
					 ,CAD.[CreatedBy]
					 ,CAD.[CreatedDate]
				 FROM [dbo].[ClientAmendmentDocument] CAD WITH(NOLOCK) 
						  
				 WHERE CAD.ClientAmendmentID = @ClientAmendmentID
					 
		

		SET NOCOUNT OFF
	END TRY

	BEGIN CATCH
		EXEC uspErrorHandling
	END CATCH;
END

GO

