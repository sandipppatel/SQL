    
   
  
    
CREATE PROCEDURE USP_SC_InsertSharedRequirementsTxn    
    @RequirementIDs VARCHAR(MAX) = NULL,    
    @PortalName VARCHAR(255),    
    @CreatedBy INT,     
 @CompanyID INT = 1    
-- =============================================      
 -- Author  : Aravindhan. R      
 -- Create date : 04-Dec-2025    
 -- Description : Insert Shared Requirements       
 -- Parameters : Exec USP_SC_InsertSharedRequirementsTxn   
   
-- =============================================      
AS    
BEGIN    
    SET NOCOUNT ON;        
    BEGIN TRY    
    
  DECLARE  @PortalNameID INT;  
  SELECT @PortalNameID = PortalNameID FROM PortalNameMaster WHERE PortalNameText = @PortalName;  
  
  DECLARE @tblReqID TABLE(rowId INT,RID INT)     
  Declare @Id int    
          
   INSERT INTO @tblReqID         
   SELECT * FROM DelimitedSplit8K(@RequirementIDs, ',')        
    
    WHILE (SELECT Count(*) From @tblReqID Where RID <> 0) > 0        
     BEGIN     
     SELECT Top 1 @Id = RID From @tblReqID     
     -- Check for duplicate active share    
     IF NOT EXISTS (    
      SELECT 1 FROM SharedRequirementsTxn     
      WHERE RequirementID = @Id     
      AND PortalNameID = @PortalNameID     
      AND CreatedBy = @CreatedBy    
      AND Status = 1    
     )           
     BEGIN    
      -- Insert transaction    
      INSERT INTO SharedRequirementsTxn (    
       RequirementID,     
       PortalNameID,     
       CreatedDate,     
       CreatedBy,     
       Status,     
       IsHighlighted    
      )    
      VALUES (    
       @Id,     
       @PortalNameID,     
       GETDATE(),     
       @CreatedBy,     
       1,     
       1    
      );            
          
       END     
        
    DELETE FROM @tblReqID WHERE RID=@Id            
   END      
    SELECT 1 as SUCCESS      
 END TRY    
    BEGIN CATCH    
        EXEC dbo.uspErrorHandling      
   SELECT 0 AS SUCCESS        
    END CATCH    
END;

GO

