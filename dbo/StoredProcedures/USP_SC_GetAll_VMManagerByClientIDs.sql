CREATE PROCEDURE [USP_SC_GetAll_VMManagerByClientIDs]    
-- =============================================      
-- Author  : Aravindhan      
-- Create date : 13-Oct-2025      
-- Description : Get All Client Portal Master List  for the given ClientIDs    
    
--exec Beta_usp_GetAll_ClientPortalMasterByClientIDs 1,'402'    
-- =============================================      
    @CompanyID TINYINT = 1,    
    @ClientIDs VARCHAR(MAX) -- comma separated list of ClientIDs    
AS    
BEGIN    
    BEGIN TRY    
        SET NOCOUNT ON;    
    
        -- Split the comma-separated ClientIDs into a table variable    
        DECLARE @ClientIDTable TABLE (ClientID INT);    
    
        INSERT INTO @ClientIDTable (ClientID)    
        SELECT TRIM(value)     
        FROM STRING_SPLIT(@ClientIDs, ',')     
        WHERE TRIM(value) <> '';           
   SELECT  
   ClientContactTxnID  AS   VMManagerID  
     ,CCT.ClientID      
     ,ClientContactName  VMManagerName  
   FROM ClientContactTxn CCT WITH (NOLOCK)      
    INNER JOIN ClientMaster CM WITH (NOLOCK)      
    ON CM.ClientID=CCT.ClientID   
  WHERE CM.CompanyID = @CompanyID    
         AND CCT.ClientID IN (SELECT ClientID FROM @ClientIDTable)    
  
    END TRY    
    BEGIN CATCH    
        EXEC dbo.uspErrorHandling;    
    END CATCH;    
END

GO

