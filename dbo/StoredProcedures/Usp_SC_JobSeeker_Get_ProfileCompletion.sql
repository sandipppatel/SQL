

  
CREATE PROCEDURE [Usp_SC_JobSeeker_Get_ProfileCompletion]  
-- =============================================  
-- Author:  Suchit Khunt  
-- Create date: 06-11-2022  
-- Description: Get job seeker profile completion  
-- EXEC Usp_SC_JobSeeker_Get_ProfileCompletion 14322  
--------------------------Update History------------------------------  
--Sr.No      Updated date    Updated By   Description   
-- 1.        11 Jan 2024    Toseef    Add @ProgressPercentage logic  
-- 2.        06 Mar 2024    Toseef    Add @ProfilePic and @PaperResume param  
-- =============================================  
-- DECLARE  
@CandidateID AS INT = NULL  
AS  
BEGIN  
SET NOCOUNT ON;  
 BEGIN TRY  
  DECLARE @BasicInformation AS BIT = 0;  
  DECLARE @JobPreferences AS BIT = 0;  
  DECLARE @VoluntaryDisclosure AS BIT = 0;  
  DECLARE @ResumeAndSkills AS BIT = 0;  
  DECLARE @Education AS BIT = 0;  
  DECLARE @WorkExperience AS BIT = 0;  
  DECLARE @WebPortfolio AS BIT = 0;  
  DECLARE @AwardsCertificates AS BIT = 0;   
  DECLARE @IsReview AS BIT = 0;   
  DECLARE @Review AS BIT = 0;   
     DECLARE @ProfilePic AS BIT = 0;  
     DECLARE @PaperResume AS BIT = 0;  
  
  IF EXISTS (SELECT TOP 1 1 FROM CandidateMaster WITH(NOLOCK) WHERE CandidateID = @CandidateID)  
   BEGIN  
    DECLARE @IsFirstName BIT =0  
    DECLARE @IsLastName BIT =0  
    DECLARE @IsEmail BIT =0  
    DECLARE @IsPhone BIT =0  
    DECLARE @IsOver18 BIT =0  
    DECLARE @IsPrefferedCommunication BIT=0  
    DECLARE @IsAddress BIT =0  
    DECLARE @IsCity BIT =0  
    DECLARE @IsState BIT =0  
    DECLARE @IsCountry BIT =0  
    DECLARE @IsPostcode BIT =0  
    DECLARE @IsDisabilityID BIT =0  
  
    SELECT @IsFirstName=CASE WHEN FirstName IS NULL OR LEN(FirstName)=0 THEN 0 ELSE 1 END  
     ,@IsLastName=CASE WHEN LastName IS NULL OR LEN(LastName)=0 THEN 0 ELSE 1 END  
     ,@IsEmail=CASE WHEN Email IS NULL OR LEN(Email)=0 THEN 0 ELSE 1 END   
     ,@IsPhone=CASE WHEN Mobile IS NULL OR LEN(Mobile)=0 THEN 0 ELSE 1 END   
     ,@IsOver18=CASE WHEN Over18Age IS NULL THEN 0 ELSE 1 END  
     ,@IsAddress=CASE WHEN VD.Address1  IS NULL OR LEN(VD.Address1)=0 THEN 0 ELSE 1 END  
     ,@IsPostcode=CASE WHEN VD.ZIPCode IS NULL OR LEN(VD.ZIPCode)=0 THEN 0 ELSE 1 END   
     ,@IsCity=CASE WHEN VD.CityID  IS NULL OR VD.CityID=0 THEN 0 ELSE 1 END  
     ,@IsState=CASE WHEN VD.StateID  IS NULL OR VD.StateID=0 THEN 0 ELSE 1 END  
     ,@IsCountry=CASE WHEN VD.CountryName  IS NULL OR LEN(VD.CountryName)=0 THEN 0 ELSE 1 END  
    FROM CandidateMaster CM WITH(NOLOCK)  
    LEFT JOIN CandidateContactTxn CCT WITH(NOLOCK)    
     ON CCT.CandidateID=CM.CandidateID    
    LEFT JOIN vw_SC_Beta_AddressDetail VD    
     ON VD.AddressID=CCT.AddressID    
    WHERE CM.CandidateID=@CandidateID  
       
    SELECT @IsDisabilityID=CASE WHEN DisabilityID>0 THEN 1 ELSE 0 END   
     FROM CandidateVoluntaryDisclosureTxn WITH(NOLOCK)  
    WHERE CandidateID=@CandidateID  
   
    SELECT @IsPrefferedCommunication=CASE WHEN (IsEmail IS NULL OR IsEmail=0)  
     AND (IsSMS IS NULL OR IsSMS=0 )  
     AND (IsPhone IS NULL OR IsPhone=0 ) THEN 0 ELSE 1 END  
    FROM CandidatePreferredCommunication WITH(NOLOCK)  
    WHERE CandidateID=@CandidateID  
     
    IF(@IsFirstName=0  
     OR @IsLastName =0  
     OR @IsEmail  =0  
     OR @IsPhone =0  
     OR @IsOver18=0  
     OR @IsPrefferedCommunication =0  
     OR @IsAddress =0  
     OR @IsCity  =0  
     OR @IsState=0  
     OR @IsCountry =0  
     OR @IsPostcode=0  
     OR @IsDisabilityID =0)  
     BEGIN  
      SET @BasicInformation = 0;  
     END  
    ELSE  
     BEGIN  
      SET @BasicInformation = 1;  
     END  
  END;  
    
    
  IF EXISTS (SELECT TOP 1 1 FROM CandidateJobSearchPriority WITH(NOLOCK) WHERE CandidateID = @CandidateID)  
   BEGIN  
    SET @JobPreferences = 1;  
   END;  
  IF (@JobPreferences = 0)  
   BEGIN  
    IF EXISTS (SELECT TOP 1 1 FROM CandidateTravel WITH(NOLOCK) WHERE CandidateID = @CandidateID)  
    BEGIN  
     SET @JobPreferences = 1;  
    END;  
   END;  
  IF (@JobPreferences = 0)  
   BEGIN  
    IF EXISTS (SELECT TOP 1 1 FROM CandidateSalary WITH(NOLOCK) WHERE CandidateID = @CandidateID)  
    BEGIN  
     SET @JobPreferences = 1;  
    END;  
   END;  
    
    
  IF EXISTS (SELECT TOP 1 1 FROM CandidateVoluntaryDisclosureTxn WITH(NOLOCK) WHERE CandidateID = @CandidateID)  
   BEGIN  
    SET @VoluntaryDisclosure = 1;  
   END;  
    
  SELECT @ResumeAndSkills=CASE WHEN Count(0)>2 then 1 ELSE 0 END  from CandidateResume CR WITH(NOLOCK)  
   INNER JOIN ResumeSKills RS WITH(NOLOCK)  
    ON RS.ResumeID=CR.ResumeID  
   INNER JOIN SkillDetail SD WITH(NOLOCK)  
    ON SD.SkillsID=RS.SkillsID  
   WHERE CR.CandidateID=@CandidateID  
      
  --IF EXISTS (SELECT TOP 1 * FROM CandidateResume WITH(NOLOCK) WHERE CandidateID = @CandidateID)  
  -- BEGIN  
  --  SET @ResumeAndSkills = 1;  
  -- END;  
  --IF (@ResumeAndSkills = 0)  
  -- BEGIN  
      
      
  --  IF EXISTS (SELECT TOP 1 * FROM CandidateProfessionalSummaryDetails WITH(NOLOCK) WHERE CandidateID = @CandidateID)  
  --   BEGIN  
  --    SET @ResumeAndSkills = 1;  
  --   END;  
  -- END;  
    
    
    
  IF EXISTS (SELECT TOP 1 1 FROM CandidateEducationTxn WITH(NOLOCK) WHERE CandidateID = @CandidateID)  
   BEGIN  
    SET @Education = 1;  
   END;  
    
  SELECT @WorkExperience=CASE WHEN COUNT(0)>0 THEN 1 ELSE 0 END FROM CandidatePastEmployment WITH(NOLOCK)  
  WHERE CandidateID=@CandidateID AND CareerBreakTypeID IS NULL  
    
  --IF EXISTS (SELECT TOP 1 * FROM CandidatePastEmployment WITH(NOLOCK) WHERE CandidateID = @CandidateID)  
  -- BEGIN  
  --  SET @WorkExperience = 1;  
  -- END;  
     
    
    
  IF EXISTS (SELECT TOP 1 1 FROM CandidateMiscellaneousLinksTxn WITH(NOLOCK) WHERE CandidateID = @CandidateID)  
   BEGIN  
    SET @WebPortfolio = 1;  
   END;  
    
    
    
  IF EXISTS (SELECT TOP 1 1 FROM CandidateAwardsAndCertificatesTxn WITH(NOLOCK) WHERE CandidateID = @CandidateID)  
   BEGIN  
    SET @AwardsCertificates = 1;  
   END;  
     
  IF EXISTS (SELECT 1 FROM CandidateReviewInformation WITH(NOLOCK) WHERE CandidateID = @CandidateID)  
   BEGIN      
    SELECT @IsReview =IsReview FROM CandidateReviewInformation WITH(NOLOCK) WHERE CandidateID = @CandidateID  
    SET @Review=1  
   END;  
  ELSE  
   BEGIN  
    SET @Review=0  
   END  
  
        IF EXISTS ( SELECT 1 FROM CandidateProfileImage WITH (NOLOCK) WHERE CandidateID = @CandidateID)  
             BEGIN  
                 SET @ProfilePic = 1;  
             END;  
  
          IF EXISTS ( SELECT 1 FROM SubmissionResume WITH (NOLOCK) WHERE CandidateID = @CandidateID AND IsActive = 1)  
             BEGIN  
                 SET @PaperResume = 1;  
             END;  
  
  SELECT @BasicInformation AS BasicInformation  
    ,@JobPreferences AS JobPreferences  
    ,@VoluntaryDisclosure AS VoluntaryDisclosure  
    ,@ResumeAndSkills AS ResumeAndSkills  
    ,@Education AS Education  
    ,@WorkExperience AS WorkExperience  
    ,@WebPortfolio AS WebPortfolio  
    ,@AwardsCertificates AS AwardsCertificates  
    ,@Review as Review  
                ,@ProfilePic as ProfilePic  
                ,@PaperResume as PaperResume  
    ,@IsReview as IsReview  
                ,(  
                    (CASE WHEN @BasicInformation = 1 THEN 1 ELSE 0 END +  
                    CASE WHEN @JobPreferences = 1 THEN 1 ELSE 0 END +  
                    CASE WHEN @VoluntaryDisclosure = 1 THEN 1 ELSE 0 END +  
                    CASE WHEN @ResumeAndSkills = 1 THEN 1 ELSE 0 END +  
                    CASE WHEN @Education = 1 THEN 1 ELSE 0 END +  
                    CASE WHEN @WorkExperience = 1 THEN 1 ELSE 0 END +  
                    CASE WHEN @WebPortfolio = 1 THEN 1 ELSE 0 END +  
                    CASE WHEN @AwardsCertificates = 1 THEN 1 ELSE 0 END +  
                    CASE WHEN @ProfilePic = 1 THEN 1 ELSE 0 END +  
                    CASE WHEN @PaperResume = 1 THEN 1 ELSE 0 END) * 100 / 10  
                ) as ProgressPercentage;  
    
 END TRY  
 BEGIN CATCH   
     EXEC uspErrorHandling;  
 END CATCH;  
SET NOCOUNT OFF;  
END

GO

