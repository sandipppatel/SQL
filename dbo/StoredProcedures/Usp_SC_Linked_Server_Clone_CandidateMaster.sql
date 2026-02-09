
  
  
  
CREATE PROCEDURE [dbo].[Usp_SC_Linked_Server_Clone_CandidateMaster]  
-- =============================================  
-- Author:  Haresh Kyada  
-- Create date: -7 DEC 2024  
-- Description: clone the candidate data  
-- =============================================  
/*      
Update History :-      
----------------------------------------------------------------------------------------------------      
SrNo.                        UpdatedDate                    UpdatedBy                     Description      
-----------------------------------------------------------------------------------------------------------             
1.							 22-Apr-2025					Srishti Gaur		Added ProfileUpdatedon            
-- =============================================      
*/ 
@LinkID AS UNIQUEIDENTIFIER = NULL,  
@FirstName AS VARCHAR(50) = NULL,  
@MiddleName AS VARCHAR(50) = NULL,  
@LastName AS VARCHAR(50) = NULL,  
@Email AS VARCHAR(255) = NULL,  
@PasswordHashEncoded AS VARCHAR(MAX) = NULL,  
@Salt AS VARBINARY = NULL,  
@Mobile AS VARCHAR(15) = NULL,  
@CandidateCode AS VARCHAR(10) = NULL,  
@Prefix VARCHAR(10) = NULL,  
@SSN VARCHAR(250) = NULL,  
@Relocation BIT = NULL,  
@OtherPhoneNumber VARCHAR(15) = NULL,  
@EmployeeSID VARCHAR(100) = NULL,  
@CandidateSourceMasterID INT = NULL,  
@CandidateSourceTxnID INT = NULL,  
@OtherCandidateSource VARCHAR(200) = NULL,  
@OtherClientJobRestrictTime DATETIME = NULL,  
@WorkExperienceTypeID INT = NULL,  
@CandidateRegistrationSourceMasterId INT = NULL,  
@Over18Age BIT = NULL,  
@SSNText VARCHAR(250) = NULL,  
@IsMemberOfMedicalProgram BIT = NULL,  
@IsRangamDirectContact BIT = NULL,  
@CountryName VARCHAR(100) = NULL,  
@CityName VARCHAR(100) = NULL,  
@Birthdate DATETIME =NULL,  
@CompanyID INT =1  
AS  
BEGIN  
 SET NOCOUNT ON;  
 BEGIN TRY  
  DECLARE @CandidateID AS INT;  
  --DECLARE @CompanyID INT=1  
  -- Check if the temporary table exists  
  IF OBJECT_ID('tempdb..#TempCandidateID') IS NOT NULL  
  BEGIN  
   DROP TABLE #TempCandidateID;  
  END;  
  DECLARE @DISID INT=0  
  SELECT @DISID=DisabilityID  
  FROM DisabilityMaster WITH(NOLOCK)  
  WHERE disabilityID IN(SELECT Keyvalue FROM AppConfig WITH(NOLOCK)   
  WHERE KeyText='Disability.Yes')  
    
  --IF(@DisabilityID=@DISID)  
  -- BEGIN  
  --  SET @CompanyID=(SELECT KeyValue FROM AppConfig WITH(NOLOCK)   
  --  WHERE KeyText='RCI.Company.SourceAbled')  
  -- END  
  -- Create a temporary table to capture the result  
  CREATE TABLE #TempCandidateID (  
   CandidateID INT  
  );  
  
  -- Execute the stored procedure and capture the result  
  INSERT INTO #TempCandidateID (CandidateID)  
  Select top 1 CandidateID from CandidateMaster cand With (Nolock) where       
    (Email =CASE WHEN @Email<>'' AND @Email IS NOT NULL THEN @Email END    
    OR    
    Mobile=CASE WHEN @Mobile<>'' AND @Mobile IS NOT NULL THEN @Mobile END    
    OR     
    Home = CASE WHEN @Mobile<>'' AND @Mobile IS NOT NULL THEN @Mobile END         
    )    
    and    
    CompanyID=@CompanyID  
  
  -- Retrieve the value from the temporary table  
  SELECT  
   @CandidateID = CandidateID  
  FROM #TempCandidateID;  
  
  -- Drop the temporary table  
  IF OBJECT_ID('tempdb..#TempCandidateID') IS NOT NULL  
  BEGIN  
   DROP TABLE #TempCandidateID;  
  END;  
  
  IF (@CandidateID IS NULL)  
  BEGIN  
   SET @CandidateID = 0;  
  END;  
  
  
  -- ================================================================================  
  -- Candidate Master  
  -- ================================================================================  
  IF (@CandidateID > 0)  
   BEGIN  
    UPDATE CandidateMaster  
    SET LinkID = @LinkID  
    WHERE CandidateID = @CandidateID;  
   END;  
  
  DECLARE @CountryID AS INT;  
  DECLARE @CityID AS INT;  
  
  SELECT @CountryID = CountryID  
  FROM CountryMaster WITH (NOLOCK)  
  WHERE CountryName = @CountryName;  
  
  SELECT @CityID = CityID  
  FROM CityMaster WITH (NOLOCK)  
  WHERE CityName = @CityName;  
  
  
  IF (@CandidateID = 0)  
   BEGIN  
    INSERT INTO CandidateMaster (LinkID, FirstName, MiddleName, LastName, Email,  
    PasswordHashEncoded, Salt, Mobile, CandidateCode,  
    CountryID, CityID, Prefix, SSN, Relocation, OtherPhoneNumber, EmployeeSID,  
    CandidateSourceMasterID, CandidateSourceTxnID, OtherCandidateSource, OtherClientJobRestrictTime,  
    WorkExperienceTypeID, CandidateRegistrationSourceMasterId, Over18Age, SSNText, IsMemberOfMedicalProgram  
    , IsRangamDirectContact, ProfileUpdatedOn,CompanyID)  
    VALUES (@LinkID, @FirstName, @MiddleName, @LastName, @Email, @PasswordHashEncoded, @Salt, @Mobile, @CandidateCode, @CountryID, @CityID, @Prefix, @SSN, @Relocation, @OtherPhoneNumber, @EmployeeSID, @CandidateSourceMasterID, @CandidateSourceTxnID, @OtherCandidateSource, @OtherClientJobRestrictTime, @WorkExperienceTypeID, @CandidateRegistrationSourceMasterId, @Over18Age, @SSNText, @IsMemberOfMedicalProgram, @IsRangamDirectContact, GETDATE(),@CompanyID);  
  
  
   SET @CandidateID = IDENT_CURRENT('CandidateMaster');  
  END;  
  ELSE  
  IF EXISTS (SELECT TOP 1  
     CandidateID  
    FROM CandidateMaster WITH (NOLOCK)  
    WHERE LinkID = @LinkID AND CompanyID=@CompanyID)  
  BEGIN  
   UPDATE CandidateMaster  
   SET FirstName = @FirstName  
      ,MiddleName = @MiddleName  
      ,LastName = @LastName  
      ,Email = @Email  
      ,PasswordHashEncoded = @PasswordHashEncoded  
      ,Salt = @Salt  
      ,Mobile = @Mobile  
      ,CandidateCode = @CandidateCode  
      ,CountryID = @CountryID  
      ,CityID = @CityID  
      ,Prefix = @Prefix  
      ,SSN = @SSN  
      ,Relocation = @Relocation  
      ,OtherPhoneNumber = @OtherPhoneNumber  
      ,EmployeeSID = @EmployeeSID  
      ,CandidateSourceMasterID = @CandidateSourceMasterID  
      ,CandidateSourceTxnID = @CandidateSourceTxnID  
      ,OtherCandidateSource = @OtherCandidateSource  
      ,OtherClientJobRestrictTime = @OtherClientJobRestrictTime  
      ,WorkExperienceTypeID = @WorkExperienceTypeID  
      ,CandidateRegistrationSourceMasterId = @CandidateRegistrationSourceMasterId  
      ,Over18Age = @Over18Age  
      ,SSNText = @SSNText  
      ,IsMemberOfMedicalProgram = @IsMemberOfMedicalProgram  
      ,IsRangamDirectContact = @IsRangamDirectContact  
      ,CompanyID=@CompanyID  
	  ,ProfileUpdatedOn = GETDATE() 
   WHERE LinkID = @LinkID AND CandidateID=@CandidateID;  
  END;  
    
 END TRY  
 BEGIN CATCH    
  EXEC uspErrorHandling;  
 END CATCH;  
 SET NOCOUNT OFF;  
END

GO

