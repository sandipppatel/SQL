CREATE PROCEDURE [Usp_IU_ClientContactTxn]  
 -- =============================================  
 -- Author: HARESH KYADA  
 -- Create date : 24-Jan-16  
 -- Description : Insert or update ClientContactTxn for individual   
 /*Parameters : Exec [Usp_IU_ClientContactTxn] 1997, 1, 'test', 'test@test.com', '789-746-5464', 'Test', '270 davidson ave', '08873', true, 1081  
*/  
 -- =============================================  
 @ClientContactTxnID INT = 0  
 ,@ClientID INT = 0  
 ,@ClientContactName VARCHAR(100) = NULL  
 ,@Email VARCHAR(255) = NULL  
 ,@ContactNumber VARCHAR(20) = NULL  
 ,@Title VARCHAR(100) = NULL  
 ,@CCTAddress1 varchar(200)= NULL   
 ,@CCTZipCode nvarchar(15)= NULL  
 ,@CCTZipCodeID INT = 0  
 ,@IsActive BIT = 0  
 ,@CreatedOrModifiedBy INT = 0   
AS  
BEGIN  
 BEGIN TRY  
  SET NOCOUNT ON;  
  
  DECLARE @ID INT  
   
  IF @ContactNumber IS NOT  NULL  
  BEGIN  
   SET @ContactNumber=REPLACE(@ContactNumber,'-','')  
  END  
   
   DECLARE @AID int = NULL, @CCTAddressID  int =null  
  
   IF ((@CCTAddress1 is not null AND @CCTAddress1 <> '')        
      OR (@CCTZipCode is not null and @CCTZipCode  <> ''))  
   BEGIN  
    ---------- Add IF Condition Statement after ask to nehalbhai while reviewing. It is added on 28/06/2016, becuase of If no data available in Table then return  nothing value, sothat add if conditional statement,   
    --SELECT @ESD_AddressID   = ISNULL(AddressID,0)  FROM dbo.ClientContactTxn WITH(NOLOCK)WHERE ClientContactTxnID = @ClientContactTxnID  
    IF EXISTS (SELECT  1  FROM dbo.ClientContactTxn WITH(NOLOCK)WHERE ClientContactTxnID = @ClientContactTxnID)  
     BEGIN  
      Select @CCTAddressID = AddressID   FROM dbo.ClientContactTxn WITH(NOLOCK)WHERE ClientContactTxnID = @ClientContactTxnID  
     END  
      
       
      --add/update addressmaster  
      IF ((@CCTAddress1 is null OR @CCTAddress1 = '')  
      AND (@CCTZipCode is not null and @CCTZipCode = ''))        
      BEGIN  
       Select @CCTAddressID = AddressID From dbo.ClientContactTxn WITH (NOLOCK) WHERE   ClientContactTxnID = @ClientContactTxnID          
       DELETE FROM AddressMaster WHERE AddressID = @CCTAddressID  
       SET @CCTAddressID = NULL  
      END  
     ELSE  
      BEGIN  
        EXEC dbo.usp_IU_AddressMaster   
         @CCTAddress1  
         ,NULL  
         ,@CCTZipCode  
         ,@CCTZipCodeID  
         ,@CCTAddressID  
         ,@AID output  
  
  
        IF (@CCTAddressID IS NULL)  
         BEGIN  
          Set @CCTAddressID = @AID  
         END  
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
     )  
    VALUES (  
     @ClientID  
     ,@CCTAddressID  
     ,RTRIM(LTRIM(@Title))  
     ,RTRIM(LTRIM(@ClientContactName))  
     ,RTRIM(LTRIM(LOWER(@Email)))  
     ,RTRIM(LTRIM(@ContactNumber))  
     ,@IsActive  
     ,@CreatedOrModifiedBy  
     ,GETDATE()  
     )  
  
    SET @ID = IDENT_CURRENT('ClientContactTxn')  
   END  
   ELSE  
   BEGIN  
    UPDATE [dbo].ClientContactTxn  
    SET ClientID = @ClientID  
     ,AddressID = @CCTAddressID  
     ,Title = RTRIM(LTRIM(@Title))  
     ,ClientContactName = RTRIM(LTRIM(@ClientContactName))  
     ,Email = RTRIM(LTRIM(LOWER(@Email)))  
     ,ContactNumber = RTRIM(LTRIM(@ContactNumber))  
     ,IsActive = @IsActive  
     ,ModifiedBy = @CreatedOrModifiedBy  
     ,ModifiedDate = GETDATE()  
    WHERE ClientContactTxnID = @ClientContactTxnID  
  
    SET @ID = @ClientContactTxnID  
   END  
  END  
  ELSE  
       BEGIN  
        Select @CCTAddressID = AddressID From dbo.ClientContactTxn WITH (NOLOCK) WHERE   ClientContactTxnID = @ClientContactTxnID  
     UPDATE [dbo].ClientContactTxn  
     SET AddressID = NULL  
     WHERE ClientContactTxnID = @ClientContactTxnID  
        --DELETE FROM ClientContactTxn WHERE ClientContactTxnID = @ClientContactTxnID  
        DELETE FROM AddressMaster WHERE AddressID = @CCTAddressID  
       END   
  
  SELECT @ID  
 END TRY  
  
 BEGIN CATCH  
  EXEC dbo.Usperrorhandling  
 END CATCH;  
END

GO

