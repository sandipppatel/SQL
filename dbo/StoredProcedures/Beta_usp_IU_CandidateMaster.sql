CREATE PROCEDURE [Beta_usp_IU_CandidateMaster]  
-- =============================================  
-- Author  : Haresh Kyada  
-- Create date : 28-10-2017   
-- Description : Insert/update Candidate master  
-- =============================================  
--SrNo.    UpdatedBy    UpdatedOn     Comments  
--1.    Brijesh     12/03/2025     CAB 10432  
--2		Haresh		29-OCT-2025	     IF(@IsUpdateForAutoFormatResume=1)  set 1 from zero due to compnayid update 14 to 1 in sourceabled profile
-- Add the parameters for the stored procedure here   
 @CandidateID INT = 0  
 ,@Prefix VARCHAR(10) = NULL  
 ,@FirstName VARCHAR(50) = NULL  
 ,@MiddleName VARCHAR(30) = NULL  
 ,@LastName VARCHAR(50) = NULL  
 ,@SSN VARCHAR(250) = NULL  
 ,@Birthdate DATETIME = NULL  
 ,@Email VARCHAR(255) = NULL   
 ,@VerifiedByEmail BIT = 0  
 ,@AdditionalInfo VARCHAR(max) = NULL  
 ,@ProfileUpdatedOn DATETIME = NULL  
 ,@Password NVARCHAR(100) = NULL  
 ,@Home VARCHAR(15) = NULL  
 ,@Mobile VARCHAR(15) = NULL  
 ,@Work VARCHAR(15) = NULL  
 ,@WorkExt VARCHAR(10) = NULL  
 ,@CreatedOrModifiedBy INT = 0  
 ,@IsRAR BIT = 0  
 ,@CompanyID TINYINT=NULL  
 ,@IsUpdateForAutoFormatResume BIT =0  
 ,@EmployeeSID VARCHAR(100) = NULL  
 ,@CountryID INT = 0  
 ,@ID INT OUTPUT  
  
AS  
BEGIN  
 BEGIN TRY  
  ---SET NOCOUNT ON added to prevent extra result sets from  
  SET NOCOUNT ON;  
  --check if candidate with same email or mobile or phone exist.  
  IF(@IsUpdateForAutoFormatResume=1)  
  BEGIN   
   SELECT @CandidateID=CandidateID  
  FROM CandidateMaster cand WITH (NOLOCK)  
  WHERE (Email = CASE  WHEN @Email <> '' AND @Email IS NOT NULL THEN   
       @Email  
      END  
   OR Mobile = CASE WHEN @Mobile <> '' AND @Mobile IS NOT NULL THEN   
       @Mobile  
      END  
   OR Mobile = CASE WHEN @Home <> ''AND @Home IS NOT NULL THEN   
       @Home  
      END  
   OR Home = CASE  WHEN @Home <> '' AND @Home IS NOT NULL THEN   
       @Home  
      END  
   OR Home = CASE WHEN @Mobile <> '' AND @Mobile IS NOT NULL THEN   
       @Mobile  
      END  
   )  
   AND CandidateID <> @CandidateID  
  END  
  
  IF(@CountryID=0)  
   SET @CountryID=1; -- Updated By Sweta -- 20 Oct 2022 to fix error for CB and monster profiles not getting open  
  IF (@CandidateID = 0 OR @CandidateID IS NULL)  
   BEGIN ----------  Insert record  
    INSERT INTO [dbo].[CandidateMaster] (  
     Prefix  
     ,FirstName  
     ,MiddleName  
     ,LastName  
     ,SSN  
     ,Birthdate  
     ,Email  
     --,Relocation  
     ,VerifiedByEmail  
     ,AdditionalInfo  
     ,ProfileUpdatedOn  
     ,Password  
     --,Fax       
     ,Mobile  
     ,Home  
     ,WORK  
     ,WorkExt  
     ,IsRAR   
     ,CreatedBy  
     ,CreatedDate  
     ,ModifiedBy  
     ,ModifiedDate  
     ,CompanyID  
     ,EmployeeSID  
     ,CountryID  
     )  
    VALUES (  
     @Prefix  
     ,RTRIM(LTRIM(@FirstName))  
     ,RTRIM(LTRIM(@MiddleName))  
     ,RTRIM(LTRIM(@LastName))  
     ,RTRIM(LTRIM(@SSN))  
     ,@Birthdate  
     ,RTRIM(LTRIM(LOWER(@Email)))  
     --,@Relocation  
     ,@VerifiedByEmail  
     ,@AdditionalInfo  
     ,GETDATE()--@ProfileUpdatedOn--commented by Nehal T - 04/04/2017  
     ,@Password  
     --,@Fax       
     ,@Mobile  
     ,@Home  
     ,@Work  
     ,@WorkExt  
     ,@IsRAR  
     ,@CreatedOrModifiedBy  
     ,GETDATE()  
     ,@CreatedOrModifiedBy  
     ,GETDATE()  
     ,@CompanyID  
     ,@EmployeeSID  
     ,@CountryID  
     )  
  
   SET @ID = IDENT_CURRENT('CandidateMaster')    
    
   IF(@SSN IS NOT NULL AND @SSN <> '') --CAB 11432    
    BEGIN    
    INSERT INTO CandidateSSNDiscrepancy (CandidateID, PreviousSSN, NewSSN, EntryStage, CreatedBy,[Status])      
    VALUES (@ID, Null, @SSN, 'Candidate Details', @CreatedOrModifiedBy,'Resolved');     
   END    
  
   END  
  ELSE  
   BEGIN ----------- Update record  
     
    DECLARE @ExistingSSN NVARCHAR(250);    
    SELECT @ExistingSSN = SSN     
    FROM CandidateMaster     
    WHERE CandidateID = @CandidateID;    
        
    IF (DBO.AESDecrypt(@ExistingSSN) <> DBO.AESDecrypt(@SSN))    
    BEGIN    
        EXEC dbo.Beta_USP_LogCandidateSSNDiscrepancy     
            @CandidateID = @CandidateID,     
            @PreviousSSN = @ExistingSSN,     
            @NewSSN = @SSN,     
            @EntryStage = 'Candidate Details',     
            @CreatedBy = @CreatedOrModifiedBy;      
    END   
  
    UPDATE [dbo].[CandidateMaster]  
    SET Prefix = RTRIM(LTRIM(@Prefix))  
     ,FirstName = RTRIM(LTRIM(@FirstName))  
     ,MiddleName = RTRIM(LTRIM(@MiddleName))  
     ,LastName = RTRIM(LTRIM(@LastName))  
     ,SSN = RTRIM(LTRIM(@SSN))  
     ,Birthdate = @Birthdate  
     ,Email = RTRIM(LTRIM(LOWER(@Email)))  
     ,VerifiedByEmail = @VerifiedByEmail  
     ,AdditionalInfo=@AdditionalInfo  
     ,ProfileUpdatedOn = GETDATE()--@ProfileUpdatedOn--commented by Nehal T - 04/04/2017  
     ,Home = @Home  
     ,Mobile = @Mobile  
     ,WORK = @Work  
     ,WorkExt = @WorkExt  
     ,IsRAR = @IsRAR  
     ,ModifiedBy = @CreatedOrModifiedBy  
     ,ModifiedDate = GETDATE()  
     ,CompanyID=@CompanyID  
     ,EmployeeSID = @EmployeeSID  
     ,CountryID = @CountryID  
    WHERE CandidateID = @CandidateID  
  
    SET @ID = @CandidateID  
   END  
  SELECT @ID  
 END TRY  
  
 BEGIN CATCH  
  EXEC dbo.uspErrorHandling  
 END CATCH;  
END

GO

