CREATE PROCEDURE [Beta_usp_U_ClientContactTxn_SetPrimary]   
--==========================================================  
-- Author :  Nipul Parikh   
-- Create date: 06/10/2022  
-- Parameters : EXEC [dbo].[Beta_usp_U_ClientContactTxn_SetPrimary]   2218  --0ACF790F-A613-4939-87B3-123E6C3D5B34  
-- Description: Set Primary Client VM Manager (CAB # 7950)  
  
   --  Shilpa Kulkarni  
   --  Update :  Added  Linked server script   
   ---  Date : 15/02/2024  
  
--==========================================================  
@ClientContactTxnID int = 0  
  
AS  
  
BEGIN  
  BEGIN TRY  
    SET NOCOUNT ON  
   
 IF @ClientContactTxnID <> 0   
  BEGIN  
  
   IF EXISTS (SELECT 1 FROM ClientContactTxn  WITH (NOLOCK) WHERE ClientContactTxnID = @ClientContactTxnID)  
    BEGIN  
     -- Mark Client Contact IsPrmary = 0 i.e. False for that client  
     UPDATE ClientContactTxn   SET IsPrimary = 0  
     WHERE ClientID IN (SELECT ClientID FROM ClientContactTxn  WITH (NOLOCK) WHERE ClientContactTxnID = @ClientContactTxnID)  
  
     -- Make user selected client contact IsPrimary = 1 i.e. True  
      UPDATE ClientContactTxn  SET IsPrimary = 1  
     WHERE ClientContactTxnID = @ClientContactTxnID  
  
     END    
  END   
     ----------------------------  Client Contact  Transaction to  delete  in Linked Server   
   
  -- BEGIN  
  --  DECLARE @IsLinked BIT  
  --   ,@LinkedServerName NVARCHAR(100)    
  --   ,@DatabaseName NVARCHAR(100)  
  --   ,@TalentChannelID INT = 0  
  --   ,@query NVARCHAR(MAX)=''  
       
   
  --  EXEC dbo.Usp_SC_LinkedServer_Existence    
  --   @TalentChannelID = @TalentChannelID,  
  --   @IsLinked = @IsLinked OUTPUT,    
  --   @LinkedServerName = @LinkedServerName OUTPUT,    
  --   @DatabaseName = @DatabaseName OUTPUT,    
  --   @StoredProcedureName = 'Beta_usp_LinkedServer_U_ClientContactTxn_SetPrimary';   
  
  --   Declare @LinkID VARCHAR(36)=NULL  
  --    SET @LinkID = (SELECT LinkID FROM ClientContactTxn  WITH(NOLOCK) WHERE ClientContactTxnID=@ClientContactTxnID)  
           
  --  IF(ISNULL(@IsLinked,0)=1)  
  --  BEGIN  
  --    SET @query =  'EXEC [' + @LinkedServerName + '].' + @DatabaseName + '.dbo.Beta_usp_LinkedServer_U_ClientContactTxn_SetPrimary  
  --                                           @LinkID = ' + ISNULL('N''' + @LinkID+ '''', 'NULL')   
  
  --   --print @query  
  --   EXEC sp_executesql @query;  
  --             END  
  --END   
       
  END TRY  
  BEGIN CATCH  
    EXEC uspErrorHandling  
  END CATCH;  
END

GO

