CREATE PROCEDURE [Usp_SC_SupportProvider_U_ContactInfo]      
-- =============================================      
-- Author  : Aravindhan      
-- Create date :  27-May-2024     
-- Description : Updates contact info   
-- =============================================      
      
@UserID INT = 0      
,@DisplayUserName VARCHAR(100) = NULL      
,@StreetAddress VARCHAR(250)      
,@CountryID INT = 0      
,@ZIPCodeID VARCHAR(10) = NULL     
,@PostalCode NVARCHAR(10) = NULL 
,@PhoneNumber VARCHAR(15) = NULL      
,@Website VARCHAR(100) = NULL      
,@JobTitleText VARCHAR(100) = NULL,   
@dtBusinessTypeTxn TT_SC_SUPPLIERREGISTRATIONTXNTABLESTYPE READONLY    
      
  
AS      
BEGIN      
	SET NOCOUNT ON;       
       
	DECLARE @SupportProviderID INT = 0     ,
	--@ZIPCodeID INT = 0      
	@CityID INT = 0
	,@AddressID INT = 0;      
      
	SELECT @SupportProviderID = SupportProviderID from Usermaster WITH(NOLOCK) WHERE UserID = @UserID;      
	SELECT @ZIPCodeID = ZIPCodeID from ZipCodeMaster WITH(NOLOCK) WHERE ZIPCode = @PostalCode;      
	SELECT @CityID = CityID from ZipCodeMaster WITH(NOLOCK) WHERE ZIPCodeID = @ZIPCodeID      
          
	BEGIN TRY       
	IF(@SupportProviderID <> 0 AND @SupportProviderID IS NOT NULL)      
	BEGIN      
		IF NOT EXISTS(SELECT 1 FROM SupportProviderContactTxn WITH(NOLOCK) WHERE SupportProviderID=@SupportProviderID)               
			BEGIN          
			INSERT INTO AddressMaster(Address1, ZIPCodeID, CountryID, CityID)          
			VALUES(@StreetAddress, @ZIPCodeID, @CountryID, @CityID)        
			SET @AddressID = IDENT_CURRENT('AddressMaster');       
			END               
			ELSE          
			BEGIN     
				SELECT @AddressID = AddressID FROM SupportProviderContactTxn WITH(NOLOCK) WHERE SupportProviderID=@SupportProviderID 
				UPDATE AddressMaster SET        
					Address1=@StreetAddress          
					,ZIPCodeID=@ZIPCodeID          
					,CountryID=@CountryID          
					,CityID=@CityID          
				WHERE AddressID=@AddressID         
				--SET @AddressID = IDENT_CURRENT('AddressMaster');       
			END          
      
			IF EXISTS(SELECT 1 FROM SupportProviderContactTxn WITH(NOLOCK) WHERE SupportProviderID=@SupportProviderID)      
			BEGIN      
				UPDATE SupportProviderContactTxn      
				SET OfficeNumber=@PhoneNumber 
				,ContactPersonName = @DisplayUserName
				,ModifiedDate=GETDATE()      
				WHERE SupportProviderID=@SupportProviderID     
			END      
      
			IF NOT EXISTS(SELECT 1 FROM SupportProviderWebsite WITH(NOLOCK) WHERE SupportProviderID=@SupportProviderID)      
			BEGIN      
				INSERT INTO SupportProviderWebsite(WebsiteText)      
				VALUES(@Website)      
			END      
			ELSE      
			BEGIN      
				UPDATE SupportProviderWebsite      
				SET WebsiteText=@Website      
				WHERE SupportProviderID=@SupportProviderID     
			END       
         
			-- Business Type Txn      
			DELETE FROM SupportProviderBusinessTypeTxn WHERE SupportProviderID=@SupportProviderID;      
                           
			INSERT INTO [dbo].[SupportProviderBusinessTypeTxn] (BusinessTypeID, SupportProviderID, CreatedBy,CreatedDate)      
			SELECT TxnTableID, @SupportProviderID, @UserID, GETDATE()       
			FROM @dtBusinessTypeTxn;      
      
			DECLARE @JobTitleID INT = NULL;    
    
			IF @JobTitleText IS NOT NULL AND @JobTitleText <> ''    
			BEGIN    
				EXEC Usp_SC_IU_JobTitleMaster    
					@JobTitleID OUTPUT,    
					@JobTitleText;    
			END;    
			UPDATE UserMaster SET         
			DisplayUsername = @DisplayUserName ,WorkPhone = @PhoneNumber,JobTitleID = @JobTitleID    
			WHERE UserID= @userID   
    
	END      
      
	SELECT @userID;       
END TRY      
BEGIN CATCH      
	EXEC dbo.uspErrorHandling;      
	END CATCH;      
	SET NOCOUNT OFF;      
END

GO

