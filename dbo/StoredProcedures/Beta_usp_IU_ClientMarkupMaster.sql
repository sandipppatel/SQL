CREATE PROCEDURE [Beta_usp_IU_ClientMarkupMaster]  
 -- =============================================  
 -- Author: Sweta Rana  
 -- Create date : 6-1-2019  
 -- Description : Insert or update ClientMarkupMaster  
 /*Parameters : Exec [Beta_usp_IU_ClientMarkupMaster]   
*/  
  
 -- =============================================  
 @MarkupID INT = 0,  
 @ClientID INT=0,  
 @MarkupTypeID INT=0,  
 @ConditionID INT =0,  
 @BillRateMin DECIMAL(18,2) = 0.00,  
 @BillRateMax DECIMAL(18,2) = 0.00,  
 @MarkupAppliedOnID INT = 0,  
 @StartDate DATETIME = NULL,  
 @EndDate DATETIME = NULL,  
 @MarkupAmount DECIMAL (18,2) = NULL,  
 @UserID INT = 0,  
 @CompanyID TINYINT = 1  
  
 AS  
BEGIN  
 BEGIN TRY  
  SET NOCOUNT ON;  
  DECLARE @MarkUpRecord INT=0;  
  
  IF(@MarkupID = 0)  
   BEGIN  
    IF  EXISTS( SELECT 1   
    FROM ClientMarkupMaster CMM WITH(NOLOCK)  
       WHERE CMM.ClientID = @ClientID   
       AND CMM.MarkupTypeID=@MarkupTypeID  
       AND CMM.ConditionID=@ConditionID  
       AND ISNULL(CMM.BillRateMin,0.00) = ISNULL(@BillRateMin,0.00)  
       AND ISNULL(CMM.BillRateMax,0.00) = ISNULL(@BillRateMax,0.00)  
       AND CMM.MarkupAppliedOnID=@MarkupAppliedOnID  
       AND CMM.CompanyID=@CompanyID  
       AND IsActive=1)  
    BEGIN  
  
     UPDATE ClientMarkupMaster SET IsActive=0   
       WHERE ClientID = @ClientID   
       AND MarkupTypeID=@MarkupTypeID  
       AND ConditionID=@ConditionID  
       AND ISNULL(BillRateMin,0.00) = ISNULL(@BillRateMin,0.00)  
       AND ISNULL(BillRateMax,0.00) = ISNULL(@BillRateMax,0.00)  
       AND MarkupAppliedOnID=@MarkupAppliedOnID  
       AND CompanyID=@CompanyID  
  
    INSERT INTO [dbo].[ClientMarkupMaster]  
       ([ClientID]  
       ,[MarkupTypeID]  
       ,[ConditionID]  
       ,[BillRateMin]  
       ,[BillRateMax]  
       ,[MarkupAppliedOnID]  
       ,[StartDate]  
       ,[EndDate]  
       ,[MarkupAmount]  
       ,[IsActive]  
       ,[CreatedDate]  
       ,[CreatedBy]  
       ,[CompanyID])  
      VALUES  
       (  
       @ClientID  
       ,@MarkupTypeID  
       ,@ConditionID  
       ,@BillRateMin  
       ,@BillRateMax  
       ,@MarkupAppliedOnID  
       ,@StartDate  
       ,@EndDate  
       ,ISNULL(@MarkupAmount,0.00)  
       ,1  
       ,GETDATE()  
       ,@UserID  
       ,@CompanyID  
         
       )  
      SET @MarkupID = IDENT_CURRENT('ClientMarkupMaster')  
      SELECT @MarkupID  
    END  
    ELSE   
    BEGIN  
  
     INSERT INTO [dbo].[ClientMarkupMaster]  
       ([ClientID]  
       ,[MarkupTypeID]  
       ,[ConditionID]  
       ,[BillRateMin]  
       ,[BillRateMax]  
       ,[MarkupAppliedOnID]  
       ,[StartDate]  
       ,[EndDate]  
       ,[MarkupAmount]  
       ,[IsActive]  
       ,[CreatedDate]  
       ,[CreatedBy]  
       ,[CompanyID])  
      VALUES  
       (  
       @ClientID  
       ,@MarkupTypeID  
       ,@ConditionID  
       ,@BillRateMin  
       ,@BillRateMax  
       ,@MarkupAppliedOnID  
       ,@StartDate  
       ,@EndDate  
       ,ISNULL(@MarkupAmount,0.00)  
       ,1  
       ,GETDATE()  
       ,@UserID  
       ,@CompanyID  
         
       )  
  
    SET @MarkupID = IDENT_CURRENT('ClientMarkupMaster')  
      SELECT @MarkupID  
    END  
       END  
  ELSE IF (@MarkupID > 0)  
  BEGIN  
    IF  EXISTS( SELECT 1   
    FROM ClientMarkupMaster CMM WITH(NOLOCK)  
       WHERE CMM.ClientID = @ClientID   
       AND CMM.MarkupTypeID=@MarkupTypeID  
       AND CMM.ConditionID=@ConditionID  
       AND ISNULL(CMM.BillRateMin,0.00) = ISNULL(@BillRateMin,0.00)  
       AND ISNULL(CMM.BillRateMax,0.00) = ISNULL(@BillRateMax,0.00)  
       AND CMM.MarkupAppliedOnID=@MarkupAppliedOnID  
       AND CMM.CompanyID=@CompanyID  
       AND IsActive=1)  
  
    BEGIN  
     UPDATE ClientMarkupMaster SET IsActive=0   
       WHERE ClientID = @ClientID   
       AND MarkupTypeID=@MarkupTypeID  
       AND ConditionID=@ConditionID  
       AND ISNULL(BillRateMin,0.00) = ISNULL(@BillRateMin,0.00)  
       AND ISNULL(BillRateMax,0.00) = ISNULL(@BillRateMax,0.00)  
       AND MarkupAppliedOnID=@MarkupAppliedOnID  
       AND CompanyID=@CompanyID  
  
        UPDATE ClientMarkupMaster   
    SET IsActive=1  
    , MarkupTypeID=@MarkupTypeID  
    , ConditionID=@ConditionID  
    , BillRateMin = ISNULL(@BillRateMin,0.00)  
       , BillRateMax = ISNULL(@BillRateMax,0.00)  
       ,MarkupAppliedOnID=@MarkupAppliedOnID  
       ,MarkupAmount=@MarkupAmount  
    WHERE MarkupID=@MarkupID  
    END  
   ELSE  
    BEGIN  
        UPDATE ClientMarkupMaster   
        SET   
     MarkupTypeID=@MarkupTypeID  
        , ConditionID=@ConditionID  
        , BillRateMin = ISNULL(@BillRateMin,0.00)  
        , BillRateMax = ISNULL(@BillRateMax,0.00)  
        ,MarkupAppliedOnID=@MarkupAppliedOnID  
        ,MarkupAmount=@MarkupAmount  
        WHERE MarkupID=@MarkupID  
    END  
      
      
  END  
   
  --======================================================================================  
  --Move data to HealthWorks Database From SourcePros  
  --======================================================================================  
  --IF(@MarkupID>0)  
  -- BEGIN  
  --  DECLARE @IsLinked BIT  
  --   ,@LinkedServerName NVARCHAR(100)    
  --   ,@DatabaseName NVARCHAR(100)  
  --   ,@TalentChannelID INT = 0  
  --   ,@query NVARCHAR(MAX)=''  
  --   ,@LinkID VARCHAR(36)=NULL  
  --   ,@ClientLinkID VARCHAR(36)=NULL  
  --   ,@MarkupTypeText VARCHAR(50)=NULL  
  
  --  EXEC dbo.Usp_SC_LinkedServer_Existence    
  --   @TalentChannelID = @TalentChannelID,  
  --   @IsLinked = @IsLinked OUTPUT,    
  --   @LinkedServerName = @LinkedServerName OUTPUT,    
  --   @DatabaseName = @DatabaseName OUTPUT,    
  --   @StoredProcedureName = 'Beta_usp_LinkedServer_IU_ClientMarkupMaster';   
      
  --  IF(ISNULL(@IsLinked,0)=1)  
  --   BEGIN  
  --    SELECT @LinkID=LinkID FROM ClientMarkupMaster CM WITH(NOLOCK) WHERE MarkupID=@MarkupID  
  --    SELECT @ClientLinkID=LinkID FROM ClientMaster CM WITH(NOLOCK) WHERE ClientID=@ClientID  
  --    select @MarkupTypeText=MarkupTypeText FROM ClientMarkupTypeMaster WITH(NOLOCK) WHERE MarkupTypeID=@MarkupTypeID  
  --    --GUID update for record if not exists  
  --    IF(@LinkID IS NULL)  
  --     BEGIN  
  --      SET @LinkID=NEWID()  
  --      UPDATE ClientMarkupMaster SET LinkID=@LinkID WHERE MarkupID=@MarkupID  
  --     END  
        
         
  --    SET @query = 'EXEC ['+@LinkedServerName+'].['+@DatabaseName+'].dbo.Beta_usp_LinkedServer_IU_ClientMarkupMaster     
  --     @LinkID= ' + ISNULL('N''' + @LinkID + '''', 'NULL')+',  
  --     @ClientLinkID= ' + ISNULL('N''' + @ClientLinkID + '''', 'NULL')+',  
  --     @MarkupTypeText=  ' + ISNULL('N''' + @MarkupTypeText + '''', 'NULL')+',  
  --     @ConditionID= ' + ISNULL('N''' + CAST(@ConditionID AS VARCHAR(20)) + '''', 'NULL')+',  
  --     @BillRateMin= ' + ISNULL('N''' + CAST(@BillRateMin AS VARCHAR(20)) + '''', 'NULL')+',  
  --     @BillRateMax= ' + ISNULL('N''' + CAST(@BillRateMax AS VARCHAR(20)) + '''', 'NULL')+',  
  --     @MarkupAppliedOnID= ' + ISNULL('N''' + CAST(@MarkupAppliedOnID AS VARCHAR(20)) + '''', 'NULL')+',  
  --     @StartDate= ' + ISNULL('N''' + CAST(@StartDate AS VARCHAR(50)) + '''', 'NULL')+',  
  --     @EndDate= ' + ISNULL('N''' + CAST(@EndDate AS VARCHAR(50)) + '''', 'NULL')+',  
  --     @MarkupAmount= ' + ISNULL('N''' + CAST(@MarkupAmount AS VARCHAR(20)) + '''', 'NULL')  
         
  --    --Print @query    
          
  --    EXEC sp_executesql @query;  
        
  --   END  
  -- END   
 END TRY  
  
 BEGIN CATCH  
  EXEC dbo.Usperrorhandling  
 END CATCH;  
END

GO

