
CREATE PROCEDURE  [Usp_SC_IU_ClientStatusTxn]  
-- =============================================  
-- Author  : Haresh Kyada    
-- Create date : 20 OCT 2022  
-- Description : Insert/update client status   

--exec Usp_SC_IU_ClientStatusTxn 4402,2,'Approved',0,1081
-- =============================================  
@ClientID INT=0,  
@ClientStatusMasterId INT=0,  
@Reason VARCHAR(100),  
@ClientRejectionID INT=0,  
@CreatedOrModifiedBy INT=0  
  
AS  
    BEGIN           
  BEGIN TRY  
     SET NOCOUNT ON;  
          
  IF @ClientRejectionID=0  
   BEGIN  
    SET @ClientRejectionID=NULL  
   END  
  
  DECLARE @ClientStatusTxnId INT=0--  ,@ClientID INT=, @ClientStatusMasterId INT=2
   

  SELECT @ClientStatusTxnId=ClientStatusTxnId FROM ClientStatusTxn WITH (NOLOCK)   
  WHERE ClientID = @ClientID  
        AND ClientStatusMasterId = @ClientStatusMasterId  ORDER BY 1 DESC
          
  IF(@ClientStatusMasterId>0 AND @ClientID>0)  
   BEGIN  
    IF(@ClientStatusTxnId=0)  
     BEGIN  
      INSERT INTO ClientStatusTxn(ClientID,ClientStatusMasterId,Reason,CreatedDate,CreatedBy)  
      VALUES(@ClientID,@ClientStatusMasterId,@Reason,GETDATE(),@CreatedOrModifiedBy);   
      
      SET @ClientStatusTxnId = IDENT_CURRENT('ClientStatusTxn');  
      IF(@ClientStatusTxnId >0 AND @ClientRejectionID IS NOT NULL)  
       BEGIN  
        INSERT INTO ClientRejectionTxn(ClientStatusTxnID,ClientRejectionID)  
        VALUES(@ClientStatusTxnId,@ClientRejectionID)  
       END   
     END  
    ELSE  
     BEGIN  
      UPDATE ClientStatusTxn SET Reason=@Reason  
       ,CreatedDate=GETDATE()  
       ,CreatedBy=@CreatedOrModifiedBy  
      WHERE ClientStatusTxnId=@ClientStatusTxnId  
        
      IF (@ClientRejectionID IS NOT NULL)  
       BEGIN  
        IF NOT EXISTS(SELECT 1 FROM ClientRejectionTxn WITH(NOLOCK) WHERE ClientStatusTxnID=@ClientStatusTxnId)  
         BEGIN  
          INSERT INTO ClientRejectionTxn(ClientStatusTxnID,ClientRejectionID)  
          VALUES(@ClientStatusTxnId,@ClientRejectionID)  
         END   
        ELSE  
         BEGIN  
          UPDATE ClientRejectionTxn SET ClientRejectionID=@ClientRejectionID WHERE ClientStatusTxnID=@ClientStatusTxnId   
         END  
       END          
     END  
  SELECT @ClientStatusTxnId
  END  
    
  SET NOCOUNT OFF;  
 END TRY  
 BEGIN CATCH  
     EXEC uspErrorHandling  
 END CATCH  
END;

GO

