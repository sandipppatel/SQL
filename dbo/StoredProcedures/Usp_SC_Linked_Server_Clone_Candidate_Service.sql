CREATE PROCEDURE [dbo].[Usp_SC_Linked_Server_Clone_Candidate_Service]        
-- =============================================        
-- Author:  Suchit Khunt        
-- Create date: 2024-09-04        
-- Description: clone the candidate data        
-- EXEC Usp_SC_Linked_Server_Clone_Candidate_Service         
-- SELECT * FROM CandidateMaster WHERE EMAIL = 'suchit-y2@yopmail.com' AND LinkID = '1B8FB715-6496-42F8-82E7-C62BEB18B327'         
-- DELETE FROM CandidateMaster WHERE EMAIL = 'suchit-y2@yopmail.com'        
-- =============================================        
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
@CandidateSourceMaster VARCHAR(100) = NULL,        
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
@CompanyID INT = 1       
        
AS        
BEGIN        
 SET NOCOUNT ON;        
 BEGIN TRY        
  DECLARE @CandidateID AS INT;        
        
  
DECLARE @CandidateSourceMasterID AS INT;  
    
   SELECT @CandidateSourceMasterID = CandidateSourceMasterID FROM CandidateSourceMaster WHERE SourceText = @CandidateSourceMaster;  
   
  
  -- Check if the temporary table exists        
  IF OBJECT_ID('tempdb..#TempCandidateID') IS NOT NULL        
  BEGIN        
   DROP TABLE #TempCandidateID;        
  END;        
        
  -- Create a temporary table to capture the result        
  CREATE TABLE #TempCandidateID (        
   CandidateID INT        
  );        
        
  -- Execute the stored procedure and capture the result        
  INSERT INTO #TempCandidateID (CandidateID)        
  EXEC Beta_usp_IsExist_CandidateWithCompany @Email = @Email        
            ,@Phone = @Mobile    
   ,@CompanyID=@CompanyID;        
        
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
        
  SELECT        
   @CountryID = CountryID        
  FROM CountryMaster WITH (NOLOCK)        
  WHERE CountryName = @CountryName;        
        
  SELECT        
   @CityID = CityID        
  FROM CityMaster WITH (NOLOCK)        
  WHERE CityName = @CityName;        
        
        
  IF (@CandidateID = 0)        
  BEGIN        
   INSERT INTO CandidateMaster (CompanyID, LinkID, FirstName, MiddleName, LastName, Email,        
   PasswordHashEncoded, Salt, Mobile, CandidateCode,        
   CountryID, CityID, Prefix, SSN, Relocation, OtherPhoneNumber, EmployeeSID,        
   CandidateSourceMasterID, CandidateSourceTxnID, OtherCandidateSource, OtherClientJobRestrictTime,        
   WorkExperienceTypeID, CandidateRegistrationSourceMasterId, Over18Age, SSNText, IsMemberOfMedicalProgram        
   , IsRangamDirectContact, ProfileUpdatedOn)        
    VALUES (@CompanyID, @LinkID, @FirstName, @MiddleName, @LastName, @Email, @PasswordHashEncoded, @Salt, @Mobile, @CandidateCode, @CountryID, @CityID, @Prefix, @SSN, @Relocation, @OtherPhoneNumber, @EmployeeSID,
	@CandidateSourceMasterID, @CandidateSourceTxnID, @OtherCandidateSource, @OtherClientJobRestrictTime, @WorkExperienceTypeID, @CandidateRegistrationSourceMasterId, @Over18Age, @SSNText, @IsMemberOfMedicalProgram, @IsRangamDirectContact, GETDATE());        
        
        
   SET @CandidateID = IDENT_CURRENT('CandidateMaster');  
   INSERT INTO CandidateRangamworksTxn(CandidateID,CompanyID,CreatedDate)  
   VALUES(@CandidateID,@CompanyID,GETDATE())  
  END;        
  ELSE        
  IF EXISTS (SELECT TOP 1        
     CandidateID        
    FROM CandidateMaster WITH (NOLOCK)        
    WHERE LinkID = @LinkID)        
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
   WHERE LinkID = @LinkID; 
   
		IF NOT EXISTS(
			SELECT 1 
			FROM CandidateRangamworksTxn WITH (UPDLOCK, HOLDLOCK)
			WHERE CandidateID = @CandidateID
		)
		BEGIN
			INSERT INTO CandidateRangamworksTxn (CandidateID, CompanyID, CreatedDate)
			VALUES (@CandidateID, @CompanyID, GETDATE());
		END
  END;        
           
      
      
  -- ================================================================================        
  -- Candidate Portal        
  -- ================================================================================     
  DECLARE @PortalID AS INT;    
    
  SET @PortalID = (SELECT TOP 1 CAST(KeyValue AS INT) FROM AppConfig WHERE KeyText = 'Portal.RangamWorks');    
    
   IF NOT EXISTS (SELECT TOP 1        
      CandidateID        
     FROM CandidatePortal WITH (NOLOCK)        
     WHERE CandidateID = @CandidateID )     
    BEGIN     
  INSERT INTO [dbo].[CandidatePortal]    
             ([PortalName]               
             ,[CandidateID]                
             ,[CreatedDate]    
             ,[PortalNameID]               
             ,[CompanyID] )    
       VALUES    
             ('RangamWorks'    
             ,@CandidateID    
             ,GETDATE()    
             ,@PortalID    
             ,@CompanyID);     
 END;    
 ELSE    
  BEGIN    
   UPdate [dbo].[CandidatePortal]              SET [PortalName]='RangamWorks'               
             ,[PortalNameID]=   @PortalID            
            WHERE CandidateID=@CandidateID    
  END    
            
  SELECT        
   @CandidateID;        
 END TRY        
 BEGIN CATCH        
  IF @@trancount > 0        
   ROLLBACK TRANSACTION;        
  EXEC uspErrorHandling;        
 END CATCH;        
 SET NOCOUNT OFF;        
END

GO

