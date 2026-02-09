  
CREATE PROCEDURE [Beta_Usp_Get_ClientGeneralDocument]  
 -- =============================================  
 -- Author: Sweta Rana  
 -- Create date : 31-oct-2018  
 -- Description : Client General Document for individual ClientGeneralDocumentID  
 --Parameters : Exec [Beta_Usp_Get_ClientGeneralDocument] @ClientGeneralDocumentID=1  
  
  
 --Modified Date : 5-11-2018  
 --Reason : Add paramter company Id  
 /*----------------------------------------------------------------------------------------------------
Update History :-
----------------------------------------------------------------------------------------------------
SrNo.      UpdatedDate              UpdatedBy                  Description
1.         12-Sep-2025           	Ravisha                    Add column DocumentType-11963 bug fix
----------------------------------------------------------------------------------------------------
*/
 -- =============================================  
 @ClientGeneralDocumentID INT = 0,  
 @CompanyID tinyint=1  
AS  
BEGIN  
 BEGIN TRY  
  SET NOCOUNT ON;  
  
  SELECT ClientGeneralDocumentID  
     ,FileDocument  
     ,FileType  
     ,FileExtension  
     ,[FileName]  
     ,[Description]  
     ,ClientID  
     ,UserName = (SELECT TOP 1 DisplayUserName FROM UserMaster UM WITH(NOLOCK) WHERE UM.UserID = ClientGeneralDocument.CreatedBy)  
     ,CreatedDate  
	 ,DocumentType
  FROM ClientGeneralDocument WITH (NOLOCK)  
  WHERE ClientGeneralDocumentID = @ClientGeneralDocumentID  
  AND CompanyID=@CompanyID  
  
  SELECT Highlight   
  FROM ClientGeneralDocumentHighlight WITH (NOLOCK)  
  WHERE ClientGeneralDocumentID = @ClientGeneralDocumentID  
  AND CompanyID=@CompanyID  
  
 END TRY  
  
 BEGIN CATCH  
  EXEC dbo.Usperrorhandling  
 END CATCH;  
END

GO

