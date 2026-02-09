
CREATE PROCEDURE[Usp_SC_SupportProvider_Get_ContractDocumentList]    
-- =============================================    
-- Author:  Ravisha Joshi    
-- Create date: 11-Aug-2023    
-- Description: to get document list for associated employer this company(supplier)    
-- =============================================    
    
@ClientReferralTxnId INT = 0  
,@PageNo INT   = 1   
,@PageSize INT=10    
AS    
     BEGIN    
        
         SET NOCOUNT ON;    
         BEGIN TRY  
		 
		 IF(@PageSize = 0)      
                 BEGIN      
                     SET @PageSize = 20      
                 END;      
             DECLARE @firstRecord INT;      
             SET @firstRecord = (@pageNo - 1) * @pageSize;    

     SELECT ClientReferralDocumentID    
        ,ClientReferralTxnId    
        ,IsActive    
        ,CreatedBy    
        ,CreatedDate    
        ,ModifiedBy    
        ,ModifiedDate    
        ,FileName    
        ,FileType    
        ,FileExtention    
    FROM ClientReferralDocumentTxn C WITH (NOLOCK)                      
      WHERE ClientReferralTxnId = @ClientReferralTxnId and IsActive = 1
	  ORDER BY ClientReferralDocumentID DESC
	   OFFSET @firstRecord ROWS FETCH NEXT @pageSize ROWS ONLY      
            OPTION(RECOMPILE);      
			
         END TRY    
         BEGIN CATCH    
             EXEC uspErrorHandling;    
         END CATCH;    
         SET NOCOUNT ON;    
     END;

GO

