        
CREATE PROCEDURE [dbo].[Beta_usp_IU_ClientMaster]        
-- =============================================        
-- Author: HARESH KYADA        
-- Create date : 09/12/2017        
-- Description : Insert or update ClientMaster for individual        
        
-- Added 3 new Paramter @EntrancePhotoFile, @EntrancePhotoName, @EntrancePhotoType for Insert -- Client entrance Photo         
        
--Updated By : Sweta Rana         
--Added New field IndustryLevel         
        
--updated By : Haresh Kyada        
--Updated Date: 02/01/2022        
--@OnboardingExecutiveID user id added        
      
--Updated by Drashti Patel 11/21/2024 CAB: 10901 : IndustryTypeID     
  -- Update By : Aravindhan   
 -- Date : 25-08-2025   
 -- Included CountryID    
-- =============================================        
 @ClientID INT = 0        
 ,@ClientName VARCHAR(100) = NULL        
 ,@Email VARCHAR(255) = NULL        
 ,@Mobile VARCHAR(20) = NULL        
 ,@Office VARCHAR(20) = NULL        
 ,@Fax VARCHAR(20) = NULL        
 ,@IsDisplayCareerPage BIT = 0        
 ,@IsActive BIT = 0        
 ,@ClientAccountTypeID INT = 0        
 ,@IsSubmissionConfirmationRequired BIT = 0        
 ,@CoolingOffPeriod INT = 0        
 ,@DrugTestCheckUrl VARCHAR(MAX) = NULL        
 ,@BackGroundCheckUrl VARCHAR(MAX) = NULL        
 ,@CreatedOrModifiedBy INT = 0        
 ,@Location VARCHAR(200)=NULL        
 ,@ZIPCode VARCHAR(20)=NULL        
 ,@ZIPCodeID INT=NULL        
 ,@ClientWebsiteText VARCHAR(100) = NULL        
 ,@ResourceCoordinatorID INT = 0        
 ,@AccountManagerID INT = 0        
 ,@TeamLeadID INT=0        
 ,@BusinessDevelopmentManagerID INT=0        
 ,@ClientCRAEmail VARCHAR(255) = NULL        
 ,@ClientPortalID INT=0        
 ,@MSPMasterID INT=0        
 ,@RangamCareID INT=0        
 ,@SDMID INT = 0        
 ,@CompanyID TINYINT=NULL        
 ,@Category Varchar(100)=NULL        
 ,@EntrancePhotoFile VARBINARY(MAX)=NULL        
 ,@EntrancePhotoName VARCHAR(300)=NULL        
    ,@EntrancePhotoType VARCHAR(255)=NULL        
 ,@ShortName varchar(10)=NULL        
 ,@IsTwoStepEnableForUser BIT=0        
 --,@IndustryLevel varchar(200)=''       
 ,@IndustryTypeID INT = 0      
 ,@PriorityCategoryID INT = 0        
 ,@ClientHoldingTxnType Beta_ClientHoldingTxn READONLY        
 ,@OnboardingExecutiveID INT=0         
 ,@ISSalaryVisible bit = 0      
 ,@CountryID INT = 0   
AS        
BEGIN        
 BEGIN TRY        
  SET NOCOUNT ON;        
        
  DECLARE @ID INT        
        
        
  IF @Mobile  IS NOT NULL        
   BEGIN        
    SET @Mobile=REPLACE(@Mobile,'-','')        
   END        
  IF @Office IS NOT  NULL        
   BEGIN        
    SET @Office=REPLACE(@Office,'-','')        
   END        
  IF @Fax IS NOT  NULL        
   BEGIN        
    SET @Fax=REPLACE(@Fax,'-','')        
   END        
  IF @PriorityCategoryID=0        
   BEGIN        
    SET @PriorityCategoryID=NULL        
   END     
   
  SET @ClientName = LTRIM(RTRIM(@ClientName));


  IF @ClientName LIKE '%[^A-Za-z0-9 \-]%'
    BEGIN
    Select 'ClientName contains invalid characters'
     -- RAISERROR('ClientName contains invalid characters.', 16, 1);
    RETURN;
    END   
    
  IF (@ClientName <> '' AND @ClientName IS NOT NULL AND @ClientAccountTypeID<>0 AND @ClientAccountTypeID IS NOT NULL)        
  BEGIN        
   IF (NOT EXISTS (SELECT 1 FROM ClientMaster WITH (NOLOCK)        
       WHERE ClientID = @ClientID))        
    BEGIN        
     INSERT INTO [dbo].ClientMaster (        
      ClientName        
      ,Email        
      ,Mobile        
      ,Office        
      ,Fax        
      ,IsDisplayCareerPage        
      ,IsActive        
      ,ClientAccountTypeID        
      ,IsSubmissionConfirmationRequired        
      ,CoolingOffPeriod        
      ,DrugTestCheckUrl        
      ,BackGroundCheckUrl        
      ,CreatedBy        
      ,CreatedDate        
      ,ClientPortalID        
      ,MSPMasterID        
      ,CompanyID        
      ,Category        
      ,EntranceFile        
      ,EntranceFileName        
      ,EntranceFileType        
      ,ShortName        
      ,IsTwoStepEnableForUser       
   ,IndustryTypeID      
      --,IndustryLevel        
      ,PriorityCategoryID        
      ,ISSalaryVisible        
      )        
     VALUES (        
RTRIM(LTRIM(@ClientName))        
      ,RTRIM(LTRIM(LOWER(@Email)))        
      ,@Mobile        
      ,@Office        
      ,@Fax        
      ,@IsDisplayCareerPage        
      ,@IsActive        
      ,@ClientAccountTypeID        
      ,@IsSubmissionConfirmationRequired        
      ,@CoolingOffPeriod        
      ,@DrugTestCheckUrl        
      ,@BackGroundCheckUrl        
      ,@CreatedOrModifiedBy        
      ,GETDATE()        
      ,@ClientPortalID        
      ,CASE WHEN @MSPMasterID>0 THEN @MSPMasterID ELSE NULL END        
      ,@CompanyID        
      ,@Category        
      ,@EntrancePhotoFile        
      ,@EntrancePhotoName        
      ,@EntrancePhotoType        
      ,@ShortName        
      ,@IsTwoStepEnableForUser      
   ,@IndustryTypeID      
      --,@IndustryLevel        
      ,@PriorityCategoryID        
      ,@ISSalaryVisible        
      )        
        
     SET @ClientID = IDENT_CURRENT('ClientMaster')        
    END        
   ELSE        
    BEGIN        
     UPDATE [dbo].ClientMaster        
     SET ClientName = RTRIM(LTRIM(@ClientName))        
      ,Email = RTRIM(LTRIM(LOWER(@Email)))        
      ,Mobile = @Mobile        
      ,Office = @Office        
      ,Fax = @Fax        
      ,IsDisplayCareerPage = @IsDisplayCareerPage        
      ,IsActive = @IsActive        
      ,ClientAccountTypeID = @ClientAccountTypeID        
      ,IsSubmissionConfirmationRequired = @IsSubmissionConfirmationRequired        
      ,CoolingOffPeriod = @CoolingOffPeriod        
      ,DrugTestCheckUrl=@DrugTestCheckUrl        
      ,BackGroundCheckUrl = @BackGroundCheckUrl        
      ,ModifiedBy = @CreatedOrModifiedBy        
      ,ModifiedDate = GETDATE()        
      ,ClientPortalID = @ClientPortalID        
      ,MSPMasterID = @MSPMasterID        
      ,CompanyID=@CompanyID        
      ,Category=@Category        
      ,ShortName=@ShortName        
      ,IsTwoStepEnableForUser=@IsTwoStepEnableForUser       
   ,IndustryTypeID = @IndustryTypeID      
      --,IndustryLevel=@IndustryLevel        
      ,PriorityCategoryID=@PriorityCategoryID        
      ,ISSalaryVisible = @ISSalaryVisible        
     WHERE ClientID = @ClientID        
        
        
     IF @EntrancePhotoFile IS NOT NULL AND @ClientID <> 0        
        BEGIN         
        UPDATE [dbo].ClientMaster        
        SET EntranceFile=@EntrancePhotoFile        
       ,EntranceFileName=@EntrancePhotoName        
       ,EntranceFileType=@EntrancePhotoType        
       WHERE ClientID=@ClientID        
        END        
        
        
     SET @ClientID = @ClientID        
    END        
  END        
        
  IF(@ClientID<>0)        
   BEGIN        
        
    --CLIENT ADDRESS        
        
    DECLARE @AddressID INT=0        
        
    IF(@ZIPCodeID = 0)        
     BEGIN          
      SELECT TOP 1 @ZIPCodeID = ZIPCodeID FROM ZIPCodeMaster WITH (NOLOCK)         
       WHERE  ZIPCode = RTRIM(LTRIM(@ZIPCode))           
     END        
    --SET AddressID for Clients        
    SELECT @AddressID=AddressID  FROM ClientAddressTxn WITH (NOLOCK) WHERE ClientID= @ClientID        
         
    IF(@ZIPCodeID > 0)         
     BEGIN          
      IF NOT EXISTS (SELECT 1 FROM ClientAddressTxn WITH (NOLOCK)         
       WHERE ClientID = @ClientID)        
        BEGIN        
        INSERT INTO [dbo].[AddressMaster](Address1,Address2,ZIPCodeID,CompanyID,CountryID)        
         VALUES ( RTRIM(LTRIM(@Location)),NULL,@ZIPCodeID,@CompanyID,@CountryID)         
        
        SET @AddressID=IDENT_CURRENT('AddressMaster')         
        IF @AddressID > 0         
         BEGIN        
          INSERT INTO  ClientAddressTxn(AddressID,ClientID,CompanyID )        
          VALUES(@AddressID,@ClientID,@CompanyID )        
         END         
       END        
      ELSE        
       BEGIN        
        UPDATE [dbo].[AddressMaster]         
         SET Address1 = RTRIM(LTRIM(@Location))         
          ,Address2 = NULL        
          ,ZIPCodeID = @ZIPCodeID        
          ,CompanyID=@CompanyID  
    ,CountryID = @CountryID  
         WHERE  AddressID = @AddressID              
       END        
     END        
    ELSE        
     BEGIN        
      DELETE FROM ClientAddressTxn WHERE ClientID =@ClientID        
      DELETE FROM AddressMaster WHERE AddressID = @AddressID        
     END        
                 
    --CLIENT WEBSITE TEXT        
    IF (@ClientWebsiteText <> '' AND @ClientWebsiteText IS NOT NULL )        
     BEGIN        
      IF (NOT EXISTS (SELECT 1 FROM ClientWebsite WITH (NOLOCK) WHERE ClientID = @ClientID))        
       BEGIN        
        INSERT INTO [dbo].ClientWebsite (ClientWebsiteText,ClientID,CompanyID)        
        VALUES (@ClientWebsiteText,@ClientID,@CompanyID)        
       END        
      ELSE        
       BEGIN        
        UPDATE [dbo].ClientWebsite        
         SET ClientWebsiteText = @ClientWebsiteText          
          ,CompanyID=@CompanyID        
        WHERE  ClientID= @ClientID        
       END        
     END        
    ELSE        
     BEGIN        
      DELETE FROM ClientWebsite WHERE ClientID=@ClientID        
     END        
        
    --CLIENT HOLDING        
    IF(@ResourceCoordinatorID=0)        
     BEGIN        
      SET @ResourceCoordinatorID=NULL        
     END        
    IF(@AccountManagerID=0)        
     BEGIN        
      SET @AccountManagerID=NULL        
     END        
    IF(@TeamLeadID=0)        
     BEGIN        
      SET @TeamLeadID=NULL        
     END        
    IF(@BusinessDevelopmentManagerID=0)        
     BEGIN        
      SET @BusinessDevelopmentManagerID=NULL        
     END        
    IF(@RangamCareID=0)        
     BEGIN        
      SET @RangamCareID=NULL        
     END         
    IF(@OnboardingExecutiveID=0)        
     BEGIN        
      SET @OnboardingExecutiveID=NULL        
     END         
            
      IF (NOT EXISTS (SELECT 1 FROM ClientHolding WITH (NOLOCK) WHERE ClientID = @ClientID))        
       BEGIN        
        INSERT INTO [dbo].ClientHolding (AccountManagerID,ResourceCoordinatorID,TeamLeadID,BusinessDevelopmentManagerID,RangamCareID,ClientID,CompanyID,SDMID,OnboardingExecutiveID)        
         VALUES (@AccountManagerID,@ResourceCoordinatorID,@TeamLeadID,@BusinessDevelopmentManagerID,@RangamCareID,@ClientID,@CompanyID,@SDMID,@OnboardingExecutiveID)        
       END        
      ELSE        
       BEGIN        
        UPDATE [dbo].ClientHolding        
        SET AccountManagerID = @AccountManagerID        
         ,ResourceCoordinatorID=@ResourceCoordinatorID        
         ,TeamLeadID=@TeamLeadID        
         ,BusinessDevelopmentManagerID=@BusinessDevelopmentManagerID        
         ,RangamCareID = @RangamCareID        
         ,CompanyID=@CompanyID        
         ,SDMID = @SDMID        
         ,OnboardingExecutiveID=@OnboardingExecutiveID        
        WHERE  ClientID= @ClientID        
       END        
             
    --CLIENT CRA        
    IF (@ClientCRAEmail <> '' AND @ClientCRAEmail IS NOT NULL )        
     BEGIN        
      IF (NOT EXISTS (SELECT 1 FROM ClientCRA WITH (NOLOCK) WHERE ClientID = @ClientID))        
       BEGIN        
        INSERT INTO [dbo].ClientCRA (ClientCRAEmail,ClientID,CompanyID)        
        VALUES (@ClientCRAEmail,@ClientID,@CompanyID)        
       END        
      ELSE        
       BEGIN        
        UPDATE [dbo].ClientCRA        
        SET ClientCRAEmail = @ClientCRAEmail        
        ,CompanyID=@CompanyID        
        WHERE  ClientID= @ClientID        
       END        
     END        
    ELSE        
     BEGIN        
      DELETE FROM ClientCRA WHERE ClientID=@ClientID        
     END        
        
    IF ((SELECT Count(1) FROM @ClientHoldingTxnType)>0)        
     BEGIN        
              
      INSERT INTO [dbo].[ClientHoldingTxn]        
      (ClientID        
       ,UserID        
       ,RoleID        
       ,IsPrimary        
       ,IsActive        
       ,CreatedBy        
       ,CreatedDate                
   ,CompanyID)        
      SELECT @ClientID        
        ,a.UserID        
        ,a.RoleID        
        ,a.IsPrimary        
        ,1        
        ,@CreatedOrModifiedBy        
        ,GETDATE()        
        ,@CompanyID        
      FROM @ClientHoldingTxnType a        
       WHERE a.ClientHoldingTxnID = 0                        
            
      UPDATE [dbo].ClientHoldingTxn        
       SET ClientID = @ClientID        
        ,UserID = a.UserID        
        ,RoleID  = a.RoleID        
        ,IsPrimary = a.IsPrimary        
        ,ModifiedBy = @CreatedOrModifiedBy        
        ,ModifiedDate = GETDATE()               
      FROM @ClientHoldingTxnType a        
       WHERE a.ClientHoldingTxnID <> 0        
        AND a.ClientHoldingTxnID = ClientHoldingTxn.ClientHoldingTxnID                
     END        
   END        
          
        
  SELECT @ClientID        
        
  --======================================================================================        
  --Move data to HealthWorks Database From SourcePros        
  --======================================================================================        
  --IF(@ClientID>0)        
  -- BEGIN        
  --  DECLARE @IsLinked BIT        
  --   ,@LinkedServerName NVARCHAR(100)          
  --   ,@DatabaseName NVARCHAR(100)        
  --   ,@TalentChannelID INT = 0        
  --   ,@query NVARCHAR(MAX)=''        
  --   ,@LinkID VARCHAR(36)=NULL        
        
  --  EXEC dbo.Usp_SC_LinkedServer_Existence          
  --   @TalentChannelID = @TalentChannelID,        
  --   @IsLinked = @IsLinked OUTPUT,          
  --   @LinkedServerName = @LinkedServerName OUTPUT,          
  --   @DatabaseName = @DatabaseName OUTPUT,          
  --   @StoredProcedureName = 'Beta_usp_LinkedServer_IU_ClientMaster';         
            
  --  IF(ISNULL(@IsLinked,0)=1)        
  --   BEGIN        
  --    SELECT @LinkID=LinkID FROM ClientMaster CM WITH(NOLOCK) WHERE ClientID=@ClientID        
              
  --    --GUID update for client if not exists        
  --    IF(@LinkID IS NULL)        
  --     BEGIN        
  --      SET @LinkID=NEWID()        
  --      UPDATE ClientMaster SET LinkID=@LinkID WHERE ClientID=@ClientID        
  --     END        
  --    --move client to healthworks        
  --    DECLARE @ClientPortalName VARCHAR(100)=NULL        
  --     ,@MSPName VARCHAR(50)=NULL        
  --     ,@PriorityCategoryName VARCHAR(50)=NULL        
  --     ,@EntrancePhotoFileVar VARCHAR(MAX)=NULL        
        
        
  --    SELECT @ClientPortalName=ClientPortalName  FROM ClientPortalMaster  WITH(NOLOCK)         
  --     WHERE ClientPortalID=@ClientPortalID        
  --    SELECT @MSPName=MSPName FROM MSPMaster  WITH(NOLOCK) WHERE MSPMasterID=@MSPMasterID        
              
  --    SELECT @PriorityCategoryName=PriorityCategoryName  FROM PriorityCategoryMaster WITH(NOLOCK)         
  --     WHERE PriorityCategoryID=@PriorityCategoryID        
              
         
  --    SET @query = 'EXEC ['+@LinkedServerName+'].['+@DatabaseName+'].dbo.Beta_usp_LinkedServer_IU_ClientMaster           
  --     @LinkID= ' + ISNULL('N''' + @LinkID + '''', 'NULL')+',        
  --     @ClientName= ' + ISNULL('N''' + @ClientName + '''', 'NULL')+',        
  --     @Email= ' + ISNULL('N''' + @Email + '''', 'NULL')+',        
  --     @Mobile= ' + ISNULL('N''' + @Mobile + '''', 'NULL')+',        
  --     @Office= ' + ISNULL('N''' + @Office + '''', 'NULL')+',        
  --     @Fax= ' + ISNULL('N''' + @Fax + '''', 'NULL')+',        
  --     @IsDisplayCareerPage= ' + ISNULL('N''' + CAST(@IsDisplayCareerPage AS VARCHAR(20)) + '''', 'NULL')+',        
  --     @IsActive= ' + ISNULL('N''' + CAST(@IsActive AS VARCHAR(20)) + '''', 'NULL')+',        
  --     @ClientAccountTypeID= ' + ISNULL('N''' + CAST(@ClientAccountTypeID AS VARCHAR(20)) + '''', 'NULL')+',        
  --     @IsSubmissionConfirmationRequired= ' + ISNULL('N''' + CAST(@IsSubmissionConfirmationRequired AS VARCHAR(20)) + '''', 'NULL')+',        
  --     @CoolingOffPeriod= ' + ISNULL('N''' + CAST(@CoolingOffPeriod AS VARCHAR(20)) + '''', 'NULL')+',        
  --     @DrugTestCheckUrl= ' + ISNULL('N''' + @DrugTestCheckUrl + '''', 'NULL')+',        
  --     @BackGroundCheckUrl= ' + ISNULL('N''' + @BackGroundCheckUrl + '''', 'NULL')+',        
  --     @Location= ' + ISNULL('N''' + @Location + '''', 'NULL')+',        
  --     @ZIPCode= ' + ISNULL('N''' + @ZIPCode + '''', 'NULL')+',        
  --     @ZIPCodeID= ' + ISNULL('N''' + CAST(@ZIPCodeID AS VARCHAR(20)) + '''', 'NULL')+',        
  --     @ClientWebsiteText= ' + ISNULL('N''' + @ClientWebsiteText + '''', 'NULL')+',        
  --     @ClientCRAEmail= ' + ISNULL('N''' + @ClientCRAEmail + '''', 'NULL')+',        
  --     @ClientPortalName= ' + ISNULL('N''' + @ClientPortalName + '''', 'NULL')+',        
  --     @MSPName= ' + ISNULL('N''' + @MSPName + '''', 'NULL')+',        
  --     @Category= ' + ISNULL('N''' + @Category + '''', 'NULL')+',        
  --     @EntrancePhotoFileVar= ' + ISNULL('N''' + @EntrancePhotoFileVar + '''', 'NULL')+',        
  --     @EntrancePhotoName= ' + ISNULL('N''' + @EntrancePhotoName + '''', 'NULL')+',        
  --     @EntrancePhotoType= ' + ISNULL('N''' + @EntrancePhotoType + '''', 'NULL')+',        
  --     @ShortName= ' + ISNULL('N''' + @ShortName + '''', 'NULL')+',        
  --     @IsTwoStepEnableForUser= ' + ISNULL('N''' + CAST(@IsTwoStepEnableForUser AS VARCHAR(20)) + '''', 'NULL')+',        
  --     @IndustryLevel= ' + ISNULL('N''' + @IndustryLevel + '''', 'NULL')+',        
  --     @PriorityCategoryName= ' + ISNULL('N''' + @PriorityCategoryName + '''', 'NULL')+',        
  --     @ISSalaryVisible= ' + ISNULL('N''' + CAST(@ISSalaryVisible AS VARCHAR(20)) + '''', 'NULL')        
               
               
               
  --    Print @query          
                
  --    EXEC sp_executesql @query;        
        
  --    IF @ClientID>0         
  --     BEGIN         
  -- SELECT @EntrancePhotoFile = EntranceFile,        
  --        @EntrancePhotoName = EntranceFileName,        
  --        @EntrancePhotoType = EntranceFileType        
  --      FROM ClientMaster WHERE LinkID = @LinkID        
        
  --        DECLARE @DynamicSQL NVARCHAR(MAX)        
  --        SET @DynamicSQL = '        
  --       UPDATE [' + @LinkedServerName + '].['+@DatabaseName+'].[dbo].ClientMaster        
  --       SET EntranceFile = @EntrancePhotoFile,        
  --        EntranceFileName = @EntrancePhotoName,        
  --        EntranceFileType = @EntrancePhotoType        
  --       WHERE LinkID = @LinkID'        
  --      print @DynamicSQL        
  --      -- Execute the dynamic SQL        
  --      EXEC sp_executesql @DynamicSQL, N'@EntrancePhotoFile VARBINARY(MAX), @EntrancePhotoName NVARCHAR(300), @EntrancePhotoType NVARCHAR(255), @LinkID VARCHAR(36)', @EntrancePhotoFile, @EntrancePhotoName, @EntrancePhotoType, @LinkID               
               
  --     END        
  --   END        
  -- END        
        
 END TRY        
        
 BEGIN CATCH        
  EXEC dbo.Usperrorhandling        
 END CATCH;        
END

GO

