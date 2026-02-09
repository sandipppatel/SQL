CREATE PROCEDURE [Beta_usp_U_ClientContactTxn_UnSubscribe]   
--==========================================================  
-- Author :  HARESH KYADA   
-- Create date: 01/19/2022  
-- Parameters : EXEC [dbo].[Beta_usp_U_ClientContactTxn_UnSubscribe]   2219, 1     
  
   --  Shilpa Kulkarni  
   --  Update :  Added  Linked server script   
   ---  Date : 15/02/2024  
  
--==========================================================  
@ClientContactTxnID int = 0  
,@IsSendRegularUpdatesToVms BIT=NULL  
AS  
  
BEGIN  
  BEGIN TRY  
    SET NOCOUNT ON  
   
 IF @ClientContactTxnID <> 0   
  BEGIN  
   IF EXISTS (SELECT 1 FROM ClientContactTxn  WITH (NOLOCK) WHERE ClientContactTxnID = @ClientContactTxnID)  
    BEGIN  
      UPDATE ClientContactTxn  SET IsEmailSubscribe = 0  
     WHERE ClientContactTxnID = @ClientContactTxnID    
    END    
  END     
  
  SELECT @ClientContactTxnID   
   ----------------------------  Client Contact  Transaction to  delete  in Linked Server   
   -- IF @ClientContactTxnID  > 0  
   --BEGIN  
   -- DECLARE @IsLinked BIT  
   --  ,@LinkedServerName NVARCHAR(100)    
   --  ,@DatabaseName NVARCHAR(100)  
   --  ,@TalentChannelID INT = 0  
   --  ,@query NVARCHAR(MAX)=''  
       
   
   -- EXEC dbo.Usp_SC_LinkedServer_Existence    
   --  @TalentChannelID = @TalentChannelID,  
   --  @IsLinked = @IsLinked OUTPUT,    
   --  @LinkedServerName = @LinkedServerName OUTPUT,    
   --  @DatabaseName = @DatabaseName OUTPUT,    
   --  @StoredProcedureName = 'Beta_usp_LinkedServer_U_ClientContactTxn_UnSubscribe';   
  
   --  Declare @LinkID VARCHAR(36)=NULL  
   --   SET @LinkID = (SELECT LinkID FROM ClientContactTxn  WITH(NOLOCK) WHERE ClientContactTxnID=@ClientContactTxnID)  
           
   -- IF(ISNULL(@IsLinked,0)=1)  
   -- BEGIN  
   --   SET @query =  'EXEC [' + @LinkedServerName + '].' + @DatabaseName + '.Beta_usp_LinkedServer_U_ClientContactTxn_UnSubscribe  
   --        @LinkID = ' + ISNULL('N''' + @LinkID+ '''', 'NULL')  
   --  print @query  
   --  EXEC sp_executesql @query;  
   -- END  
   --END   
  END TRY  
  BEGIN CATCH  
    EXEC uspErrorHandling  
  END CATCH;  
END

GO

