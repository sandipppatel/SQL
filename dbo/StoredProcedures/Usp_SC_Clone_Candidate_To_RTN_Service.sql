CREATE PROCEDURE [dbo].[Usp_SC_Clone_Candidate_To_RTN_Service]      
-- =============================================        
-- Author:  Sandip Patel     
-- Create date: 25 Sep 2024        
-- Description: Return No value, (It performed in RW: to clone the candidate profile to RTN (Rangam-TA))
-- EXEC Usp_SC_Clone_Candidate_To_RTN_Service 2781, 2
-- SELECT * FROM CandidateMaster ORDER BY 1 DESC      
-- =============================================        
@CandidateID AS INT = 0,      
@TalentChannelID INT = 0      
AS      
BEGIN      
 SET NOCOUNT ON;      
 BEGIN TRY      
      
 Return 0;    
 DECLARE @CompanyID AS INT = 1; 
 
 /*   
    SET @CompanyID = (SELECT TOP 1 CompanyID FROM LinkedServerMaster    
    WHERE TalentChannelID = @TalentChannelID);    
    
  -- step:1 check if link-id data is exist in table of HW if not then assign        
  IF NOT EXISTS (SELECT      
     1      
    FROM CandidateMaster WITH (NOLOCK)      
    WHERE CandidateID = @CandidateID      
    AND LinkID IS NOT NULL)      
  BEGIN      
   UPDATE CandidateMaster      
   SET LinkID = NEWID()      
   WHERE CandidateID = @CandidateID;      
  END;      
      
  IF NOT EXISTS (SELECT      
     1      
    FROM CandidateProfileImage WITH (NOLOCK)      
    WHERE CandidateID = @CandidateID      
    AND LinkID IS NOT NULL)      
  BEGIN      
   UPDATE CandidateProfileImage      
   SET LinkID = NEWID()      
   WHERE CandidateID = @CandidateID;      
  END;      
      
  -- step:2 check the all information about linked server        
  DECLARE @IsLinked BIT      
      ,@LinkedServerName NVARCHAR(100)      
      ,@DatabaseName NVARCHAR(100);      
      
	  -- Remove this condition
  EXEC dbo.USP_SC_Get_CheckLinkedServerExistence @TalentChannelID = @TalentChannelID      
               ,@IsLinked = @IsLinked OUTPUT      
               ,@LinkedServerName = @LinkedServerName OUTPUT      
               ,@DatabaseName = @DatabaseName OUTPUT      
               ,@StoredProcedureName = 'Usp_SC_Linked_Server_Clone_Candidate_Service';      
      
      
  -- step:3 if linked server is exist then clone the candidate master data        
  IF (@IsLinked = 1)      
  BEGIN     
      
   -- step:4 Declare variables to store values from the temp table        
   DECLARE @LinkID UNIQUEIDENTIFIER      
       ,@FirstName VARCHAR(50)      
       ,@MiddleName VARCHAR(50)      
       ,@LastName VARCHAR(50)      
       ,@Email VARCHAR(255)      
       ,@PasswordHashEncoded VARCHAR(MAX)      
       ,@Salt VARBINARY(MAX)      
       ,@Mobile VARCHAR(15)      
       ,@CandidateCode VARCHAR(10)      
       ,@Prefix VARCHAR(10)      
       ,@SSN VARCHAR(250)      
       ,@Relocation BIT      
       ,@OtherPhoneNumber VARCHAR(15)      
       ,@EmployeeSID VARCHAR(100)      
       ,@CandidateSourceMaster VARCHAR(100) = 'Rangamworks'       
       ,@CandidateSourceTxnID INT      
       ,@OtherCandidateSource VARCHAR(200)      
       ,@OtherClientJobRestrictTime DATETIME      
       ,@WorkExperienceTypeID INT      
       ,@CandidateRegistrationSourceMasterId INT      
       ,@Over18Age BIT      
       ,@SSNText VARCHAR(250)      
       ,@IsMemberOfMedicalProgram BIT      
       ,@IsRangamDirectContact BIT      
       ,@CountryName VARCHAR(100)      
       ,@CityName VARCHAR(100) ;      
      
      
   -- step:5 Assign values from the temporary table to the variables        
   SELECT      
    @LinkID = cm.LinkID      
      ,@FirstName = cm.FirstName      
      ,@MiddleName = cm.MiddleName      
      ,@LastName = cm.LastName      
      ,@Email = cm.Email      
      ,@PasswordHashEncoded = cm.PasswordHashEncoded      
      ,@Salt = cm.Salt      
      ,@Mobile = cm.Mobile      
      ,@CandidateCode = cm.CandidateCode      
      ,@Prefix = cm.Prefix      
      ,@SSN = cm.SSN      
      ,@Relocation = cm.Relocation      
      ,@OtherPhoneNumber = cm.OtherPhoneNumber      
      ,@EmployeeSID = cm.EmployeeSID      
      ,@OtherCandidateSource = cm.OtherCandidateSource      
      ,@OtherClientJobRestrictTime = cm.OtherClientJobRestrictTime      
      ,@WorkExperienceTypeID = cm.WorkExperienceTypeID      
      ,@CandidateRegistrationSourceMasterId = cm.CandidateRegistrationSourceMasterId      
      ,@Over18Age = cm.Over18Age      
      ,@SSNText = cm.SSNText      
      ,@IsMemberOfMedicalProgram = cm.IsMemberOfMedicalProgram      
      ,@IsRangamDirectContact = cm.IsRangamDirectContact      
      ,@CountryName = co.CountryName      
      ,@CityName = ci.CityName      
   FROM CandidateMaster cm WITH (NOLOCK)      
   LEFT JOIN CountryMaster co WITH (NOLOCK)      
    ON cm.CountryID = co.CountryID      
   LEFT JOIN CityMaster ci WITH (NOLOCK)      
    ON cm.CityID = ci.CityID      
   WHERE CandidateID = @CandidateID;      
      
      
      
   -- Step:6 pass the required information to the linked server procedure to clone the data         
   DECLARE @query NVARCHAR(MAX);      
   DECLARE @params NVARCHAR(MAX);      
    
   SET @query = 'EXEC [' + @LinkedServerName + '].'      
   + @DatabaseName + '.dbo.Usp_SC_Linked_Server_Clone_Candidate_Service '      
   + '@LinkID = @LinkID, '      
   + '@FirstName = @FirstName, '      
   + '@MiddleName = @MiddleName, '      
   + '@LastName = @LastName, '      
   + '@Email = @Email, '      
   + '@PasswordHashEncoded = @PasswordHashEncoded, '      
   + '@Salt = @Salt, '  -- Salt passed as a parameter        
   + '@Mobile = @Mobile, '      
   + '@CandidateCode = @CandidateCode, '      
   + '@Prefix = @Prefix, '  -- New parameter        
   + '@SSN = @SSN, '  -- New parameter        
   + '@Relocation = @Relocation, '  -- New parameter        
   + '@OtherPhoneNumber = @OtherPhoneNumber, '  -- New parameter        
   + '@EmployeeSID = @EmployeeSID, '  -- New parameter        
   + '@CandidateSourceMaster = @CandidateSourceMaster, '  -- New parameter        
   + '@CandidateSourceTxnID = @CandidateSourceTxnID, '  -- New parameter        
   + '@OtherCandidateSource = @OtherCandidateSource, '  -- New parameter        
   + '@OtherClientJobRestrictTime = @OtherClientJobRestrictTime, '  -- New parameter        
   + '@WorkExperienceTypeID = @WorkExperienceTypeID, '  -- New parameter        
   + '@CandidateRegistrationSourceMasterId = @CandidateRegistrationSourceMasterId, '  -- New parameter        
   + '@Over18Age = @Over18Age, '  -- New parameter        
   + '@SSNText = @SSNText, '  -- New parameter        
   + '@IsMemberOfMedicalProgram = @IsMemberOfMedicalProgram, '  -- New parameter        
   + '@IsRangamDirectContact = @IsRangamDirectContact, '  -- New parameter         
   + '@CountryName = @CountryName, '  -- New parameter        
   + '@CityName = @CityName, '  -- New parameter        
   + '@CompanyID = @CompanyID '  -- New parameter           
  ;      
      
   SET @params = N'@LinkID UNIQUEIDENTIFIER, @FirstName NVARCHAR(100), @MiddleName NVARCHAR(100),         
   @LastName NVARCHAR(100), @Email NVARCHAR(100), @PasswordHashEncoded NVARCHAR(max),        
   @Salt VARBINARY(MAX), @Mobile NVARCHAR(20), @CandidateCode NVARCHAR(50),        
   @Prefix VARCHAR(10), @SSN VARCHAR(250), @Relocation BIT, @OtherPhoneNumber VARCHAR(15),         
   @EmployeeSID VARCHAR(100), @CandidateSourceMaster VARCHAR(100), @CandidateSourceTxnID INT,         
   @OtherCandidateSource VARCHAR(200), @OtherClientJobRestrictTime DATETIME,         
   @WorkExperienceTypeID INT, @CandidateRegistrationSourceMasterId INT, @Over18Age BIT,         
   @SSNText VARCHAR(250), @IsMemberOfMedicalProgram BIT, @IsRangamDirectContact BIT,         
     @CountryName VARCHAR(100), @CityName VARCHAR(100), @CompanyID INT';  -- New parameters        
      
   PRINT (@query);      
      
   -- Step 7: Execute the dynamic SQL        
   EXEC sp_executesql @query      
         ,@params      
         ,@LinkID = @LinkID      
         ,@FirstName = @FirstName      
         ,@MiddleName = @MiddleName      
         ,@LastName = @LastName      
         ,@Email = @Email      
         ,@PasswordHashEncoded = @PasswordHashEncoded      
         ,@Salt = @Salt      
         ,@Mobile = @Mobile      
         ,@CandidateCode = @CandidateCode      
         ,@Prefix = @Prefix      
         ,@SSN = @SSN      
         ,@Relocation = @Relocation      
         ,@OtherPhoneNumber = @OtherPhoneNumber      
         ,@EmployeeSID = @EmployeeSID      
         ,@CandidateSourceMaster = @CandidateSourceMaster      
         ,@CandidateSourceTxnID = @CandidateSourceTxnID      
         ,@OtherCandidateSource = @OtherCandidateSource      
         ,@OtherClientJobRestrictTime = @OtherClientJobRestrictTime      
         ,@WorkExperienceTypeID = @WorkExperienceTypeID      
         ,@CandidateRegistrationSourceMasterId = @CandidateRegistrationSourceMasterId      
         ,@Over18Age = @Over18Age      
         ,@SSNText = @SSNText      
         ,@IsMemberOfMedicalProgram = @IsMemberOfMedicalProgram      
         ,@IsRangamDirectContact = @IsRangamDirectContact      
         ,@CountryName = @CountryName      
         ,@CityName = @CityName      
         ,@CompanyID = @CompanyID ;      
      
     
  
  END
  
 */
 END TRY      
 BEGIN CATCH      
  EXEC uspErrorHandling;      
 END CATCH;      
 SET NOCOUNT OFF;      
END

GO

