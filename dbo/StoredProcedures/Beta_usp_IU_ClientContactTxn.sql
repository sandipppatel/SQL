CREATE PROCEDURE [Beta_usp_IU_ClientContactTxn]    
 -- =============================================    
 -- Author: HARESH KYADA    
 -- Create date : 09/12/2017    
 -- Description : Insert or update ClientContactTxn for individual     
 /*Parameters : Exec [Usp_IU_ClientContactTxn] 1997, 1, 'test', 'test@test.com', '789-746-5464', 'Test', '270 davidson ave', '08873', true, 1081    
 /*        
 Change History        
 Sr,No       Name          Date           Changes    
 1)   Shilpa Kulkarni  15/02/2024 Added  Linked server script  
 2)      Srishti Gaur     19/06/2024    Insert or Update LinkedInURL from Table      
 =============================================        
 */    
 */  
   
  @ClientContactTxnID INT = 0    
 ,@ClientID INT = 0    
 ,@ClientContactName VARCHAR(100) = NULL    
 ,@Email VARCHAR(255) = NULL    
 ,@ContactNumber VARCHAR(20) = NULL    
 ,@Title VARCHAR(100) = NULL    
 ,@CCTAddress1 varchar(200)= NULL     
 ,@CCTZipCode VARCHAR(20)= NULL    
 ,@CCTZipCodeID INT= NULL    
 ,@IsActive BIT = 0    
 ,@CreatedOrModifiedBy INT = 0    
 ,@CompanyID TINYINT=NULL  
 ,@LinkedInURL varchar(500)=NULL    
AS    
BEGIN    
 BEGIN TRY    
  SET NOCOUNT ON;    
    
  DECLARE @ID INT    
  IF @ContactNumber IS NOT  NULL    
   BEGIN    
    SET @ContactNumber=REPLACE(@ContactNumber,'-','')    
   END    
     
  DECLARE @AddressID INT=NULL    
  --Program Office Location    
      
  IF(@CCTZipCodeID = 0 )    
   BEGIN      
    SELECT TOP 1 @CCTZipCodeID = ZIPCodeID FROM ZIPCodeMaster WITH (NOLOCK)     
    WHERE  ZIPCode = RTRIM(LTRIM(@CCTZipCode))       
   END    
    
  IF (@CCTZipCodeID>0)    
   BEGIN        
    --SET AddressID for Program Manager    
    SELECT @AddressID=AddressID  FROM ClientContactTxn WITH (NOLOCK)     
     WHERE ClientContactTxnID= @ClientContactTxnID     
    IF(@CCTZipCodeID > 0)     
     BEGIN      
      IF @AddressID IS NULL OR @AddressID=0    
        BEGIN    
        INSERT INTO [dbo].[AddressMaster](Address1,Address2,ZIPCodeID,CompanyID,LinkID)    
         VALUES ( RTRIM(LTRIM(@CCTAddress1)),NULL,@CCTZipCodeID,@CompanyID,NEWID())     
    
        SET @AddressID=IDENT_CURRENT('AddressMaster')            
       END    
      ELSE    
       BEGIN    
        UPDATE [dbo].[AddressMaster]     
         SET Address1 = RTRIM(LTRIM(@CCTAddress1))     
          ,Address2 = NULL    
          ,ZIPCodeID = @CCTZipCodeID    
          ,CompanyID=@CompanyID    
         WHERE  AddressID = @AddressID    
        UPDATE ClientContactTxn SET AddressID=@AddressID WHERE ClientContactTxnID=@ClientContactTxnID    
       END    
     END    
    ELSE    
     BEGIN    
      UPDATE ClientContactTxn SET AddressID=NULL WHERE ClientContactTxnID =@ClientContactTxnID    
      DELETE FROM AddressMaster WHERE AddressID = @AddressID    
     END    
      END    
    
    
  IF (@ClientID <> 0     
   AND @ClientID IS NOT NULL     
   AND @ClientContactName <> ''     
   AND @ClientContactName IS NOT NULL    
   AND @Title <> ''     
   AND @Title IS NOT NULL)    
   --OR  (@CCTAddressID <> 0)    
   BEGIN    
    IF (@ClientContactTxnID=0 OR     
     NOT EXISTS (SELECT 1 FROM ClientContactTxn WITH (NOLOCK) WHERE ClientContactTxnID = @ClientContactTxnID))    
     BEGIN    
      INSERT INTO [dbo].ClientContactTxn (    
       ClientID    
       ,AddressID    
       ,Title    
       ,ClientContactName    
       ,Email    
       ,ContactNumber    
       ,IsActive    
       ,CreatedBy    
       ,CreatedDate    
       ,CompanyID         
       ,LinkId  
    ,LinkedInURL)    
      VALUES (    
       @ClientID    
       ,@AddressID    
       ,RTRIM(LTRIM(@Title))    
       ,RTRIM(LTRIM(@ClientContactName))    
       ,RTRIM(LTRIM(LOWER(@Email)))    
       ,RTRIM(LTRIM(@ContactNumber))    
       ,@IsActive    
       ,@CreatedOrModifiedBy    
       ,GETDATE()    
       ,@CompanyID    
       ,NewID()    
       ,@LinkedInURL)    
    
      SET @ID = IDENT_CURRENT('ClientContactTxn')    
     END    
    ELSE    
     BEGIN    
      UPDATE [dbo].ClientContactTxn    
      SET ClientID = @ClientID    
       ,AddressID = @AddressID    
       ,Title = RTRIM(LTRIM(@Title))    
       ,ClientContactName = RTRIM(LTRIM(@ClientContactName))    
       ,Email = RTRIM(LTRIM(LOWER(@Email)))    
       ,ContactNumber = RTRIM(LTRIM(@ContactNumber))    
       ,IsActive = @IsActive    
       ,ModifiedBy = @CreatedOrModifiedBy    
       ,ModifiedDate = GETDATE()    
       ,CompanyID=@CompanyID    
    ,LinkedInURL=@LinkedInURL  
      WHERE ClientContactTxnID = @ClientContactTxnID    
         
      SET @ID = @ClientContactTxnID    
     END    
   END      
    
  SELECT @ID    
    
  ----------------------------  Client Contact  Transaction to insert/Update in Linked Server     
    
  --IF(@ClientID>0)    
  -- BEGIN    
  --  DECLARE @IsLinked BIT    
  --   ,@LinkedServerName NVARCHAR(100)      
  --   ,@DatabaseName NVARCHAR(100)    
  --   ,@TalentChannelID INT = 0    
  --   ,@query NVARCHAR(MAX)=''    
  --   ,@LinkID VARCHAR(36) = NULL     
     
  --  EXEC dbo.Usp_SC_LinkedServer_Existence      
  --   @TalentChannelID = @TalentChannelID,    
  --   @IsLinked = @IsLinked OUTPUT,      
  --   @LinkedServerName = @LinkedServerName OUTPUT,      
  --   @DatabaseName = @DatabaseName OUTPUT,      
  --   @StoredProcedureName = 'Beta_usp_LinkedServer_IU_ClientContactTxn';     
    
  --    SELECT @LinkID = LinkID FROM ClientContactTxn WITH(NOLOCK) WHERE ClientContactTxnID=@ID    
    
  --   IF(@LinkID IS NULL)    
  --    BEGIN    
  --     SET @LinkID=NEWID()    
  --     UPDATE ClientContactTxn SET LinkID = @LinkID  WHERE ClientContactTxnID=@ID    
  --    END    
    
  --  IF(ISNULL(@IsLinked,0)=1)    
  --  BEGIN    
  --   Declare @LinkIDForClient VARCHAR(36)=NULL    
  --   SELECT @LinkIDForClient = LinkID FROM ClientMaster  WITH(NOLOCK) WHERE ClientID=@ClientID    
    
  --   SET @query = 'EXEC ['+@LinkedServerName+'].['+@DatabaseName+'].dbo.Beta_usp_LinkedServer_IU_ClientContactTxn       
  --    @ClientContactName = ' + ISNULL('N''' + @ClientContactName + '''', 'NULL')+',    
  --    @Email = ' + ISNULL('N''' + @Email + '''', 'NULL')+',    
  --    @ContactNumber = ' + ISNULL('N''' + @ContactNumber + '''', 'NULL')+',    
  --    @Title = ' + ISNULL('N''' + @Title + '''', 'NULL')+',    
  --    @CCTAddress1 = ' + ISNULL('N''' + @CCTAddress1 + '''', 'NULL')+',    
  --    @CCTZipCode = ' + ISNULL('N''' + @CCTZipCode + '''', 'NULL')+',    
  --    @CCTZipCodeID = ' + ISNULL(CAST(@CCTZipCodeID AS NVARCHAR(20)), 'NULL')+',    
  --    @IsActive = ' + ISNULL('N''' + CAST(@IsActive AS VARCHAR(20)) + '''', 'NULL')+',    
  --    @LinkID = ' + ISNULL('N''' + @LinkID + '''', 'NULL')+',    
  --    @LinkIDForClient = ' + ISNULL('N''' + @LinkIDForClient + '''', 'NULL')    
    
         
  --   BEGIN TRY    
  --    EXEC sp_executesql @query;    
  --   END TRY    
  --   BEGIN CATCH    
  --    EXEC dbo.Usperrorhandling    
  --   END CATCH;    
  --  END    
  --END     
 END TRY    
                 
 BEGIN CATCH    
  EXEC dbo.Usperrorhandling    
 END CATCH;    
END

GO

