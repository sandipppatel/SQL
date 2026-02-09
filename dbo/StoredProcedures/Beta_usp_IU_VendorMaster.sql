CREATE PROCEDURE [Beta_usp_IU_VendorMaster]    
 -- =============================================    
 -- Author :HARESH KYADA     
 -- Create date : 09/13/2017    
 -- Description : Insert or Update of dbo.VendorMaster    
 --Parameters : Exec [Usp_IU_VendorMaster]     
 -- =============================================    
 /*      
 Change History      
 Sr,No       Name     Date     Changes       
 1)    Shailesh Desai        16 Nov 2023        Added CountryId in Table    
 2)    Bhavesh Rabari  07 June 2024  Added LinkedIN URL  
 3)    Aravindhan   31-Dec-2025     assigned the org anme to vendor Name if it is null  
 =============================================      
 */      
  @VendorID INT = 0    
 ,@VendorTypeID INT =0    
 ,@VendorTINumber INT=0    
 ,@OrganizationName VARCHAR(100)=NULL    
 ,@VendorName VARCHAR(100)=NULL     
 ,@VendorAliasText VARCHAR(200)=NULL    
 ,@Email VARCHAR(255)=NULL    
 ,@Location VARCHAR(200)=NULL    
 ,@ZIPCode VARCHAR(20)=NULL    
 ,@ZIPCodeID INT=NULL    
 ,@VendorWebsiteText VARCHAR(255)=NULL    
 ,@Mobile VARCHAR(20)=NULL    
 ,@Office VARCHAR(20)=NULL    
 ,@Fax VARCHAR(20)=NULL    
 ,@IsBlackListed BIT=0    
 ,@IsSubscribed BIT=0    
 ,@IsActive BIT=0    
 ,@IsSubContractor BIT=0    
 ,@SubContractor VARCHAR(1000)=NULL    
 ,@CreatedOrModifiedBy INT =0    
 ,@CompanyID TINYINT=NULL    
 ,@CountryID INT =0    
 ,@LinkedInURL varchar(500)=NULL  
AS    
BEGIN    
 BEGIN TRY    
  SET NOCOUNT ON; 
  
  IF(ISNULL(@VendorName, '') = '')
BEGIN
    SET @VendorName =  @OrganizationName 
END

  IF(@VendorAliasText='')    
   BEGIN    
    SET @VendorAliasText=NULL    
   END    
      
  IF(@VendorWebsiteText='')    
   BEGIN    
    SET @VendorWebsiteText=NULL    
   END    
    
  IF(@VendorTINumber=0)    
   BEGIN    
    SET @VendorTINumber=NULL    
   END    
    
  IF @Mobile IS NOT NULL OR @Mobile<>''    
   BEGIN    
    SET @Mobile=REPLACE(@Mobile,'-','')    
   END    
  IF @Office IS NOT  NULL OR @Office<>''    
   BEGIN    
    SET @Office=REPLACE(@Office,'-','')    
   END    
  IF @Fax IS NOT  NULL OR @Fax<>''    
   BEGIN    
    SET @Fax=REPLACE(@Fax,'-','')    
   END    
    
  IF NOT EXISTS(SELECT 1 FROM VendorMaster WITH(NOLOCK) WHERE VendorID=@VendorID)    
   BEGIN    
    INSERT INTO VendorMaster(VendorName    
       ,OrganizationName    
       ,Email    
       ,IsSubContractor    
       ,IsActive    
       ,VendorTypeID    
       ,CompanyID    
       ,IsBlackListed    
       ,Mobile    
       ,Office    
       ,Fax    
       ,IsSubscribed    
       ,CreatedBy    
       ,CreatedDate    
       ,CountryID    
    ,LinkedInURL  
       )    
      VALUES( @VendorName    
        ,@OrganizationName    
        ,@Email    
        ,@IsSubContractor    
        ,@IsActive    
        ,@VendorTypeID    
        ,@CompanyID    
        ,@IsBlackListed    
        ,@Mobile    
        ,@Office    
        ,@Fax    
        ,@IsSubscribed    
        ,@CreatedOrModifiedBy    
        ,GETDATE()    
        ,@CountryID  
  ,@LinkedInURL)    
    SET @VendorID=IDENT_CURRENT('VendorMaster')    
   END    
  ELSE    
   BEGIN    
    UPDATE  VendorMaster SET VendorName=@VendorName    
       ,OrganizationName=@OrganizationName    
       ,Email=@Email    
       ,IsSubContractor=@IsSubContractor    
       ,IsActive=@IsActive    
       ,VendorTypeID=@VendorTypeID    
       ,CompanyID=1    
       ,IsBlackListed=@IsBlackListed    
       ,Mobile=@Mobile    
       ,Office=@Office    
       ,Fax=@Fax    
       ,IsSubscribed=@IsSubscribed    
       ,ModifiedBy=@CreatedOrModifiedBy    
       ,ModifiedDate=GETDATE()    
       ,CountryID=@CountryID    
    ,LinkedInURL=@LinkedInURL  
      WHERE VendorID=@VendorID    
   END    
  IF @VendorID<>0    
   BEGIN    
    IF(@VendorAliasText IS NOT NULL)    
     BEGIN    
      IF NOT EXISTS(SELECT  1 FROM VendorAliasName WITH(NOLOCK) WHERE VendorID=@VendorID)    
       BEGIN    
        INSERT INTO VendorAliasName(VendorAliasText,VendorID,CompanyID)    
         VALUES(@VendorAliasText,@VendorID,@CompanyID)    
       END    
      ELSE    
       BEGIN    
        UPDATE VendorAliasName SET VendorAliasText=@VendorAliasText    
         ,CompanyID=@CompanyID    
        WHERE VendorID=@VendorID    
       END    
     END    
    ELSE    
     BEGIN    
      DELETE VendorAliasName WHERE VendorID=@VendorID    
     END    
    
    IF(@VendorWebsiteText IS NOT NULL)    
     BEGIN    
      IF( NOT EXISTS(SELECT  1 FROM VendorWebsite WITH(NOLOCK) WHERE VendorID=@VendorID))    
       BEGIN    
        INSERT INTO VendorWebsite(VendorWebsiteText,VendorID,CompanyID)    
         VALUES(@VendorWebsiteText,@VendorID,@CompanyID)    
       END    
      ELSE    
       BEGIN    
        UPDATE VendorWebsite SET VendorWebsiteText=@VendorWebsiteText    
         ,CompanyID=@CompanyID    
        WHERE VendorID=@VendorID    
       END    
     END    
    ELSE    
     BEGIN    
      DELETE VendorWebsite WHERE VendorID=@VendorID    
     END    
    
    IF(@VendorTINumber IS NOT NULL)    
     BEGIN    
      IF NOT EXISTS(SELECT  1 FROM VendorTIN WITH(NOLOCK) WHERE  VendorID=@VendorID)    
       BEGIN    
        INSERT INTO VendorTIN(VendorTINumber,VendorID,CompanyID)    
         VALUES(@VendorTINumber,@VendorID,@CompanyID)    
       END    
      ELSE    
       BEGIN    
        UPDATE VendorTIN SET VendorTINumber=@VendorTINumber    
         ,CompanyID=@CompanyID    
        WHERE VendorID=@VendorID    
       END    
     END    
    ELSE    
     BEGIN    
      DELETE VendorTIN WHERE VendorID=@VendorID    
     END    
    
        
    
    --VENDOR ADDRESS    
    DECLARE @AddressID INT=0    
    IF(@ZIPCodeID = 0)    
     BEGIN      
      SELECT TOP 1 @ZIPCodeID = ZIPCodeID FROM ZIPCodeMaster WITH (NOLOCK)     
      WHERE  ZIPCode = RTRIM(LTRIM(@ZIPCode))       
     END    
     --SET AddressID for Clients    
    SELECT @AddressID=AddressID  FROM VendorAddressTxn WITH (NOLOCK) WHERE VendorID= @VendorID    
     
    IF(@ZIPCodeID > 0)     
     BEGIN      
      IF NOT EXISTS (SELECT 1 FROM VendorAddressTxn WITH (NOLOCK)     
       WHERE VendorID = @VendorID)    
        BEGIN    
        INSERT INTO [dbo].[AddressMaster](Address1,Address2,ZIPCodeID,CompanyID)    
         VALUES ( RTRIM(LTRIM(@Location)),NULL,@ZIPCodeID,@CompanyID)     
    
        SET @AddressID=IDENT_CURRENT('AddressMaster')     
        IF @AddressID > 0     
         BEGIN    
          INSERT INTO  VendorAddressTxn(AddressID,VendorID,CompanyID )    
          VALUES(@AddressID,@VendorID,@CompanyID )    
         END     
        END    
       ELSE    
        BEGIN    
         UPDATE [dbo].[AddressMaster]     
          SET Address1 = RTRIM(LTRIM(@Location))     
           ,Address2 = NULL    
           ,ZIPCodeID = @ZIPCodeID    
           ,CompanyID=@CompanyID    
          WHERE  AddressID = @AddressID          
        END    
      END    
     ELSE    
      BEGIN    
       DELETE FROM VendorAddressTxn WHERE VendorID =@VendorID    
       DELETE FROM AddressMaster WHERE AddressID = @AddressID    
      END    
        
    IF(@IsSubContractor=1)    
     BEGIN    
      EXEC Beta_usp_IU_VendorAsSubContractor @VendorID,@SubContractor,@CompanyID    
     END    
    ELSE    
     BEGIN    
      DELETE FROM VendorAsSubContractor WHERE VendorID=@VendorID AND CompanyID=@CompanyID    
     END    
    
   END    
  SELECT @VendorID    
 END TRY    
    
 BEGIN CATCH    
  EXEC dbo.Usperrorhandling    
 END CATCH;    
END

GO

