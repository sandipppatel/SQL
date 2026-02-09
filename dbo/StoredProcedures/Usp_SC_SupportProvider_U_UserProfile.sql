
CREATE PROCEDURE[Usp_SC_SupportProvider_U_UserProfile]  
-- =============================================  
-- Author  : Shilpa Kulkarni  
-- Create date : 15-May- 2024 
-- Description : Update User Account - Support Provider User Profile  
-- EXEC command :   
-- =============================================   
 @FirstName VARCHAR(50) = NULL   
,@LastName VARCHAR(50) = NULL   
,@HiringManagerEmail VARCHAR(255) = NULL   
,@Phone VARCHAR(100) = NULL   
,@JobTitleText VARCHAR(200) = NULL  
,@IsEmail BIT=0  
,@IsPhone BIT=0  
,@IsSMS BIT=0  
,@UserID INT = 0              
,@ZIPCodeID INT = 0  
,@CityName VARCHAR(100) = NULL  
,@StateName VARCHAR(100) = NULL  
,@StateShortName VARCHAR(3)=NULL  
,@CountryName VARCHAR(100)=NULL  
,@CountryShortName VARCHAR(5)=NULL  
,@ZIPCode VARCHAR(8) = NULL  
,@Address VARCHAR(250)=NULL  
,@Latitude NUMERIC(9, 6) = NULL  
,@Longitude NUMERIC(9, 6) = NULL  
,@TimeZone INT = 0  
,@TimeFormat VARCHAR(50) = NULL  
,@DateFormat VARCHAR(50) = NULL  
,@Language INT = 0  
  
  
AS  
BEGIN  
 BEGIN TRY  
 SET NOCOUNT ON;                 
  --BEGIN TRANSACTION;         
     BEGIN  
  DECLARE @SupportProviderID INT = 0;     
  SELECT @SupportProviderID = SupportProviderID from SupportProviderUserTxn WITH(NOLOCK) where UserID = @UserID          
------------------------------------ Job Title Text Insert/Update Begin ----------------------------------------------------------------------------------  
  DECLARE @JobTitleID INT = NULL;  
  
   IF @JobTitleText IS NOT NULL  
                        AND @JobTitleText <> ''  
                         BEGIN  
                             EXEC Usp_SC_IU_JobTitleMaster  
                                  @JobTitleID OUTPUT,  
                                  @JobTitleText;  
                         END;  
  
------------------------------------ Job Title Text Insert/Update END ----------------------------------------------------------------------------------  
   DECLARE @FullName VARCHAR(100);  
   SET @FullName = CONCAT(@FirstName,' ',@LastName);  
  
-------------------------------------preffered communication  
    IF NOT EXISTS(SELECT 1 FROM UserPreferredCommunication WITH(NOLOCK) WHERE UserID=@UserID)  
     BEGIN  
      INSERT INTO UserPreferredCommunication(UserID,IsEmail,IsPhone,IsSMS)  
      VALUES(@UserID,@IsEmail,@IsPhone,@IsSMS)  
     END  
    ELSE  
     BEGIN  
      UPDATE UserPreferredCommunication  
       SET IsEmail=@IsEmail  
       ,IsPhone=@IsPhone  
       ,IsSMS=@IsSMS  
      WHERE UserID=@UserID  
     END  
    --End preffered communication  
        
------------------ ADDRESS START  ----------------------  
    DECLARE @AddressID INT = 0  
    DECLARE @tblZipcodeID TABLE(ID INT)  
    INSERT INTO @tblZipcodeID (ID)  
    EXEC Usp_SC_IU_ZIPCodeMaster 0,@ZIPCode,@CityName,@StateName,@StateShortName,@CountryName,@CountryShortName,@Latitude,@Longitude,null,null  
       
    SELECT @ZipcodeID =ID FROM @tblZipcodeID         
    IF(@ZipcodeID>0)  
     BEGIN  
      IF EXISTS (SELECT 1 FROM SupportProviderAddressTxn WITH(NOLOCK) WHERE SupportProviderId=@SupportProviderID)  
       BEGIN  
        SELECT @AddressID=AddressID FROM SupportProviderAddressTxn  WITH(NOLOCK) WHERE SupportProviderId=@SupportProviderID  
        UPDATE AddressMaster SET Address1=@Address,ZIPCodeID=@ZIPCodeID WHERE AddressID=@AddressID  
       END  
      ELSE  
       BEGIN  
        INSERT into Addressmaster(Address1,Address2,ZIPCodeID,CompanyID) VALUES(@Address,null,@ZipCodeID,1)   
        SET @AddressID=IDENT_CURRENT('AddressMaster')  
        INSERT INTO SupportProviderAddressTxn(AddressID,SupportProviderId) VALUES(@AddressID,@SupportProviderID)  
       END  
     END  
  
  
------------------  ADDRESS END  ----------------------  
   
   UPDATE UserMaster SET DisplayUsername = @FullName ,WorkPhone = @Phone,JobTitleID = @JobTitleID WHERE UserID= @userID  
------------------------------------ Local Setting  Insert/Update Begin ----------------------------------------------------------------------------------     
   IF EXISTS (SELECT 1 FROM LocalSettings WITH(NOLOCK) WHERE UserID=@UserID)  
    BEGIN  
       UPDATE [dbo].[LocalSettings] SET  
       [TimeZone] = @TimeZone  
       ,[DateFormat] = @DateFormat  
       ,[TimeFormat] = @TimeFormat  
       ,[WeekDay] = 1  
       ,[Calender] = 1  
       ,[Language] = @Language             
       ,[ModifiedBy] = @UserID  
       ,[ModifiedDate] = GETDATE()  
       WHERE [UserID] = @UserID  
      END   
      
     ELSE  
     BEGIN  
     INSERT INTO [dbo].[LocalSettings]  
        ([TimeZone]  
        ,[DateFormat]  
        ,[TimeFormat]  
        ,[WeekDay]  
        ,[Calender]  
        ,[Language]  
        ,[CreatedBy]  
        ,[CreatedDate]            
        ,[UserID])  
     VALUES   
        (@TimeZone  
        ,@DateFormat  
        ,@TimeFormat  
        ,1  
        ,1  
        ,@Language  
        ,@UserID  
        ,GETDATE()                           
        ,@UserID)  
    END   
        
        
  
     
  END;                                                         
  --COMMIT TRANSACTION;   
  
 SELECT 1;  
 SET NOCOUNT OFF;  
 END TRY  
 BEGIN CATCH  
  EXEC dbo.uspErrorHandling;  
 END CATCH;  
END;

GO

