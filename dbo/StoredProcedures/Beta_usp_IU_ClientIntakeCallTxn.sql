CREATE PROCEDURE [Beta_usp_IU_ClientIntakeCallTxn]  
-- =============================================  
--Author  : Nehal Thakkar  
--Created On : 02/16/2022  
--Description : [Beta_usp_IU_ClientIntakeCallTxn]  
--Parameters : exec Beta_usp_IU_ClientIntakeCallTxn    
-- =============================================  
@IntakeCallTxnID INT =0,   
@ClientID INT =0,   
@IntakeCallOrSpotlightCallNotes VARCHAR(MAX) = NULL,  
@CompanyID TINYINT=NULL,  
@CreatedOrModifiedBy INT = 0  
AS  
BEGIN  
 BEGIN TRY  
  SET NOCOUNT ON;  
  DECLARE @ID INT=0  
   IF (@ClientID <> 0 AND @ClientID IS NOT NULL)  
    BEGIN  
     INSERT INTO [dbo].ClientIntakeCallTxn  
       (ClientID  
       ,IntakeCallOrSpotlightCallNotes  
       ,CompanyID  
       ,CreatedBy  
       ,CreatedDate  
       )  
      VALUES  
       (  
        @ClientID  
        ,@IntakeCallOrSpotlightCallNotes  
        ,@CompanyID  
        ,@CreatedOrModifiedBy  
        ,GETDATE()  
       )   
      SET @ID=IDENT_CURRENT('ClientIntakeCallTxn')   
        
  
  
  
    END   
    
  SELECT @ID  
  
  --======================================================================================  
  --Move data to HealthWorks Database From SourcePros  
  --======================================================================================  
  --IF(@ID>0)  
  -- BEGIN  
  --  DECLARE @IsLinked BIT  
  --   ,@LinkedServerName NVARCHAR(100)    
  --   ,@DatabaseName NVARCHAR(100)  
  --   ,@TalentChannelID INT = 0  
  --   ,@query NVARCHAR(MAX)=''  
  --   ,@LinkID VARCHAR(36)=NULL  
  --   ,@ClientLinkID VARCHAR(36)=NULL  
  
  --  EXEC dbo.Usp_SC_LinkedServer_Existence    
  --   @TalentChannelID = @TalentChannelID,  
  --   @IsLinked = @IsLinked OUTPUT,    
  --   @LinkedServerName = @LinkedServerName OUTPUT,    
  --   @DatabaseName = @DatabaseName OUTPUT,    
  --   @StoredProcedureName = 'Beta_usp_LinkedServer_IU_ClientIntakeCallTxn';   
      
  --  IF(ISNULL(@IsLinked,0)=1)  
  --   BEGIN  
  --    SELECT @LinkID=LinkID FROM ClientIntakeCallTxn CM WITH(NOLOCK) WHERE IntakeCallTxnID=@ID  
  --    SELECT @ClientLinkID=LinkID FROM ClientMaster CM WITH(NOLOCK) WHERE ClientID=@ClientID  
  
  --    --GUID update for client if not exists  
  --    IF(@LinkID IS NULL)  
  --     BEGIN  
  --      SET @LinkID=NEWID()  
  --      UPDATE ClientIntakeCallTxn SET LinkID=@LinkID WHERE  IntakeCallTxnID=@ID  
  --     END        
  
  --    SET @query = 'EXEC ['+@LinkedServerName+'].['+@DatabaseName+'].dbo.Beta_usp_LinkedServer_IU_ClientIntakeCallTxn     
  --     @LinkID= ' + ISNULL('N''' + @LinkID + '''', 'NULL')+',  
  --     @ClientLinkID= ' + ISNULL('N''' + @ClientLinkID + '''', 'NULL')+',  
  --     @IntakeCallOrSpotlightCallNotes= ' + ISNULL('N''' + @IntakeCallOrSpotlightCallNotes + '''', 'NULL')  
         
  --    Print @query            
  --    EXEC sp_executesql @query;        
  --   END  
  -- END  
  
  SET NOCOUNT OFF;  
 END TRY  
 BEGIN CATCH  
  EXEC uspErrorHandling  
 END CATCH;  
END

GO

