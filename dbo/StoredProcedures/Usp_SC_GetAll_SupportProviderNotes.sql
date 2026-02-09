CREATE PROCEDURE[Usp_SC_GetAll_SupportProviderNotes]        
-- =============================================        
-- Author  : Apeksha Patel        
-- Create date : 29-Nov-2019        
-- Description : Get All SupportProvider notes by SupportProviderid        
--Parameters : Exec [Usp_SC_GetAll_SupportProviderNotes] 4646 ,0    
-- =============================================  
-- Updated By  : Shilpa Kulkarni  
-- Updated Date : 18-Feb-2025  
-- Description : To Add pagination for Provider notes 
----------------------------------------------------  
@PageNo INT = 0,  
@PageSize INT = 0,  
@SupportProviderID INT  = 0,        
@SupportProviderContactTxnID INT = 0        
AS        
 BEGIN        
  SET NOCOUNT ON;        
  BEGIN TRY        
    DECLARE @firstRecord INT              
    SET @firstRecord = (@pageNo - 1) * @pageSize    
      
  IF (@SupportProviderID > 0  AND @SupportProviderID IS NOT NULL) AND (@SupportProviderContactTxnID > 0 AND @SupportProviderContactTxnID IS NOT NULL)        
   BEGIN               
    SELECT         
     CN.SupportProviderNotesID        
     ,CN.SupportProviderID        
     ,CN.Notes        
     ,CN.CreatedBy        
     , CN.CreatedDate        
     ,UM.DisplayUserName AS CreatedByName        
     ,COUNT(1) OVER() AS TotalCount        
     ,(SELECT COUNT(1)        
      FROM SupportProviderNotesFileTxn  WITH (NOLOCK)        
      WHERE SupportProviderNotesID = CN.SupportProviderNotesID   
      AND IsActive = 1) AS TotalFiles        
     ,CN.SupportProviderContactTxnID    
     ,SPM.SupportProviderName    
      FROM SupportProviderNotes CN WITH(NOLOCK)        
      INNER JOIN UserMaster UM WITH(NOLOCK)   
     ON UM.UserID = CN.CreatedBy     
      INNER JOIN SupportProviderMaster SPM WITH(NOLOCK)   
     ON SPM.SupportProviderID = CN.SupportProviderID    
      WHERE CN.SupportProviderID = @SupportProviderID   
     AND CN.SupportProviderContactTxnID = @SupportProviderContactTxnID        
      ORDER BY CN.CreatedDate DESC   
    OFFSET @firstRecord ROWS              
    FETCH NEXT @pageSize ROWS ONLY              
    OPTION (RECOMPILE);   
   END;        
  ELSE        
  BEGIN        
   SELECT         
    CN.SupportProviderNotesID        
    ,CN.SupportProviderID       
    ,SPM.SupportProviderName    
    ,CN.Notes        
    ,CN.CreatedBy        
    , CN.CreatedDate        
    ,UM.DisplayUserName  AS CreatedByName        
    ,COUNT(1) OVER() AS TotalCount        
    ,(SELECT COUNT(1)        
     FROM SupportProviderNotesFileTxn  WITH (NOLOCK)        
     WHERE SupportProviderNotesID = CN.SupportProviderNotesID  
     AND IsActive = 1) AS TotalFiles        
   FROM SupportProviderNotes CN WITH(NOLOCK)        
   LEFT JOIN UserMaster UM WITH(NOLOCK)   
    ON UM.UserID = CN.CreatedBy      
   INNER JOIN SupportProviderMaster SPM WITH(NOLOCK)   
    ON SPM.SupportProviderID = CN.SupportProviderID    
   WHERE CN.SupportProviderID = @SupportProviderID   
    AND CN.SupportProviderContactTxnID = 0        
   ORDER BY CN.CreatedDate DESC  
   OFFSET @firstRecord ROWS              
   FETCH NEXT @pageSize ROWS ONLY              
   OPTION (RECOMPILE);   
   END;        
           
    END TRY        
    BEGIN CATCH        
        EXEC dbo.uspErrorHandling;        
    END CATCH;        
END;

GO

