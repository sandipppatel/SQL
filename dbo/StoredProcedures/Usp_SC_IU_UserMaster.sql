  
  
  CREATE PROCEDURE[dbo].[Usp_SC_IU_UserMaster]    
-- =============================================    
-- Author: HARESH KYADA    
-- Create date : 14th SEPT 2022    
-- Description : Insert or update user for talent arbor    
-- =============================================    
@DisplayUserName VARCHAR(100) = NULL,    
@Email    VARCHAR(255) = NULL,    
@Password VARCHAR(255) = NULL,    
@IsActive BIT          = 0,    
@Phone    VARCHAR(15)  = NULL,    
@Extension VARCHAR(5)   = NULL,    
@CompanyID INT=1,    
@PasswordHashEncoded NVARCHAR(4000) = NULL,    
@Salt AS VARBINARY(32) = NULL,    
@UserID INT OUTPUT    
AS    
     BEGIN    
         BEGIN TRY    
             SET NOCOUNT ON;    
     
             DECLARE @NewCreatedID INT    
    DECLARE @OldUserID INT=0    
        
    DECLARE @CreatedOrModifiedBy INT=55  -- auto generated    
        
    --DECLARE @CompanyID TINYINT=1 -- default 1    
    
             IF @Phone IS NOT NULL    
                 BEGIN    
                     SET @Phone = REPLACE(@Phone, '-', '');    
                 END;    
            DECLARE  @Fax VARCHAR(15)  = NULL    
                   
       
   IF @Email IS NULL    
    BEGIN    
     SET @Email=''    
    END     
   IF @Password IS NULL    
    BEGIN    
     SET @Password=''    
    END    
         
   -- Insert or Update UserMaster for Hiring manager user    
   DECLARE @StartDate DATE= NULL, @EndDate DATE= NULL, @FromID INT= 0;    
                
   SET @StartDate = '2016-01-01';    
            SET @EndDate = '2100-12-31';    
    
       
   --find userid if exists with an email    
   SELECT @OldUserID = UserID FROM UserMaster WITH (NOLOCK) WHERE UserEmail = @Email AND RoleID = 40 -- employer role     
       
   IF @OldUserID IS NULL    
    BEGIN    
     SET @OldUserID=0    
    END    
           
   IF @OldUserID>0    
    BEGIN    
     UPDATE [dbo].UserMaster    
      SET    
       Password=@Password,    
       DisplayUserName = @DisplayUserName,    
       WorkPhone = @Phone,    
       UserEmail = @Email,    
       IsActive=@IsActive     
      WHERE UserID = @OldUserID    
       AND RoleID = 40;    

	   IF(@PasswordHashEncoded IS NOT NULL AND @PasswordHashEncoded != '')
	   BEGIN
	   UPDATE [dbo].UserMaster SET PasswordHashEncoded=@PasswordHashEncoded    
       ,Salt=@Salt    WHERE UserID = @OldUserID    
       AND RoleID = 40;
	   END;
     
     UPDATE UserCompanyTxn SET IsActive=@IsActive WHERE UserID=@OldUserID    
         
     UPDATE FromEmailMaster SET IsActive=@IsActive WHERE UserID=@OldUserID    
     SET @UserID=@OldUserID    
    END;    
   ELSE    
    BEGIN             
     IF LEN(@Email)>0 AND LEN(@Password)>0 AND @OldUserID=0    
      BEGIN    
       INSERT INTO [dbo].UserMaster    
       (UserEmail,    
        Password,    
        LocationID,    
        RoleID,    
        IsActive,    
        IsRemote,    
        DisplayUserName,    
        WorkPhone,    
        Extension,    
        CompanyID,    
        IsCallScriptEnabled,    
        CellPhone,    
        LinkedInProfileUrl    
        ,PasswordHashEncoded    
        ,Salt    
       )    
       VALUES    
       (@Email,    
        @Password,    
        4, -- By Default USA Location For Emloyer    
        40, -- By Default Role For Emloyer    
        @IsActive,    
        1,    
        @DisplayUserName,    
        @Phone,    
        @Extension,    
        @CompanyID,    
        0,    
        NULL,    
        NULL,    
        @PasswordHashEncoded    
        ,@Salt    
       );    
       SET @OldUserID = IDENT_CURRENT('UserMaster');    
                    
       INSERT INTO [dbo].FromEmailMaster(Email,UserName,Password,CompanyServerID,IsActive,UserID,ClientAccountTypeID,CompanyID)    
       VALUES('staffing@rangam.com','spstaffing@rangam.com','5ggIG59jeP3LQjrxW+sIJFZ+4/Pm/jE2O40v0fSfsL6Ql2NAhYqjoLtnUucaAgsc',    
        2, -- CompanyServerID    
        1,--isactive    
        @OldUserID,    
        1,--client account    
        @CompanyID    
       );    
       SET @FromID=IDENT_CURRENT('FromEmailMaster');    
       IF(@FromID>0)    
        BEGIN    
         INSERT INTO [dbo].UserCompanyTxn(UserID,ClientAccountTypeID,FromEmailID,IsActive,IsDefaultLogin,CompanyID)    
VALUES(@OldUserID,1,@FromID,@IsActive,1,@CompanyID);    
        END    
           
       INSERT INTO [dbo].UserActiveTo(UserActiveToDate,UserID,CompanyID)    
       VALUES(GETDATE(),@OldUserID,@CompanyID);    
    
       INSERT INTO [dbo].RemoteUserLogin(UserID,StartDate,EndDate,CompanyID)    
       VALUES(@OldUserID,@StartDate,@EndDate,@CompanyID);    
           
       INSERT INTO [dbo].UserRoles(RoleID,UserID,CompanyID)    
       VALUES(40,@OldUserID,@CompanyID);    
       SET @UserID=@OldUserID    
      END           
    END                     
         END TRY    
         BEGIN CATCH    
             EXEC dbo.Usperrorhandling;    
         END CATCH;    
     END;

GO

