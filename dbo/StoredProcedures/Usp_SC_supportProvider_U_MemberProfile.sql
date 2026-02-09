CREATE PROCEDURE[dbo].[Usp_SC_supportProvider_U_MemberProfile]        
-- =============================================        
-- Author  : Shilpa Kulkarni       
-- Create date : 15-May-2024         
-- Description : Get All Record for Support Provider        
-- Parameters : Exec [Usp_SC_supportProvider_U_MemberProfile] 42,32        
-- =============================================        
@UserID INT = 0,        
@SupportProviderID INT = 0,        
@UserEmail Varchar(50) =null,        
@FirstName Varchar(20) =null,        
@LastName Varchar(20) =null,        
@PhoneNumber Varchar(20) =null,        
@JobTitle Varchar(20) =null,        
@RoleID INT = 0,        
@IsPrimaryContact Bit = 0,        
@CreatedBy INT = 0,
@CountryID INT=0,
@StateID INT=0
AS        
 BEGIN        
  BEGIN TRY        
  SET NOCOUNT ON;        
        
   Declare @JobTitleID INT = NULL;        
   Declare @ID INT = NULL;        
        
   IF @JobTitle IS NOT NULL AND @JobTitle <> ''        
   BEGIN        
    EXEC Usp_SC_IU_JobTitleMaster        
    @JobTitleID OUTPUT,        
    @JobTitle;        
   END;        
        
   Update UserMaster         
    SET        
   DisplayUserName = Concat(@FirstName+' ',+@LastName),        
   RoleId = @RoleID,        
   JobTitleID = @JobTitleID,        
   WorkPhone = @PhoneNumber,        
   ModifiedDate = GetDate(), 
   CountryID=@CountryID,
   StateID=@StateID
   Where UserID = @UserID        
        
   select @ID = @@ROWCOUNT;        
        
   IF(@IsPrimaryContact = 1)        
    BEGIN        
    IF(EXISTS (SELECT 1 FROM SupportProviderContactTxn WITH (NOLOCK) WHERE UserId = @UserID))        
     BEGIN         
      Update [dbo].SupportProviderContactTxn         
      set         
      ContactPersonName = Concat(@FirstName+' ',+@LastName),        
      OfficeNumber = @PhoneNumber,        
      Title = @JobTitle,        
      Email = @UserEmail,        
      ModifiedBy = @CreatedBy,        
      ModifiedDate = GetDate(),   
      IsPrimary=@IsPrimaryContact  
      where Userid = @UserID        
     END        
    ELSE        
     BEGIN         
      INSERT INTO [dbo].SupportProviderContactTxn        
      (SupportProviderID,        
      ContactPersonName,        
      OfficeNumber,        
      Title,        
      Email,        
      CreatedBy,        
      CreatedDate,        
      IsActive,        
      UserID  
   ,IsPrimary)        
      Values        
      (        
      @SupportProviderID ,       
      Concat(@FirstName+' ',+@LastName),        
      @PhoneNumber,        
      @JobTitle,        
      @UserEmail,        
      @CreatedBy,        
      GetDate(),        
      1,        
      @UserID,@IsPrimaryContact)        
     END        
    END   
  ELSE  
 BEGIN  
  Update [dbo].SupportProviderContactTxn         
  set         
    ContactPersonName = Concat(@FirstName+' ',+@LastName),        
    OfficeNumber = @PhoneNumber,        
    Title = @JobTitle,        
    Email = @UserEmail,        
    ModifiedBy = @CreatedBy,        
    ModifiedDate = GetDate(),   
    IsPrimary=@IsPrimaryContact  
    where Userid = @UserID        
 END  
        
   select @ID;        
        
  END TRY        
  BEGIN CATCH        
   EXEC dbo.Usperrorhandling;                
  END CATCH;        
 END;

GO

