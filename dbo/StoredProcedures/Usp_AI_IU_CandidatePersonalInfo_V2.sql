
  
CREATE PROCEDURE [dbo].[Usp_AI_IU_CandidatePersonalInfo_V2]      
 -- =============================================      
 -- Author      : Sunil Jadhav.      
 -- Create date : 21-01-2025      
 -- Description : Candidate Personal Info store in Table.      
 -- Parameters  : Exec [dbo].[Usp_AI_IU_CandidatePersonalInfo_V2]     
 --Change History       
 --Sr.No   Name            Date              Reason                  Change      
 --1       Sunil Jadhav    03 Dec 2025       CAB -                   Added isNull  for Candidate Name   
 --2       Deepali H       02 Jan 2026       Error Handling Report   Add CompanyID condition to fetch ResumeId ( Line 49 )  
 --3       Sunil Jadhav    20 Jan 2026       Error Handling          Added top 1 in experinceDetailID Select  
 -- =============================================      
 --DECLARE  
  @CandidateID INT = 0    
 ,@FirstName VARCHAR(50) = NULL    
 ,@MiddleName VARCHAR(30) = NULL    
 ,@LastName VARCHAR(50) = NULL    
 ,@Email VARCHAR(255) = NULL    
 ,@Mobile VARCHAR(15) = NULL    
 ,@Home VARCHAR(15) = NULL    
 ,@Address1 VARCHAR(200) = NULL    
 ,@Address2 VARCHAR(200) = NULL    
 ,@ZIPCode NVARCHAR(15) = NULL    
 ,@ZIPCodeID INT = NULL    
 ,@CountryID INT = NULL    
 ,@LinkedInProfile  VARCHAR (250)=0    
 ,@OverallExperience DECIMAL (5,2)=0    
 ,@Summary VARCHAR (Max)=0    
    
AS      
BEGIN      
 BEGIN TRY      
  SET NOCOUNT ON;    
  DECLARE @CreatedOrModifiedBy INT =55    
         ,@AddressID INT = 0    
         ,@CompanyID INT = 0  
         ,@ExperiencesID INT =NULL    
         ,@ExperienceDetailID INT =0    
         ,@ResumeID INT = 0  
    SET @CompanyID = (Select CompanyID from CandidateMaster With (NOLOCK) WHERE CandidateID =@CandidateID )     
    SET @ResumeID =(SELECT Top 1 ResumeID from CandidateResume With (NOLOCK) 
	                 WHERE CandidateID =@CandidateID   
                     AND CompanyID=@CompanyID 
					 Order By ResumeID DESC)    
      
    
IF @ResumeID > 0 AND NOT EXISTS (    
                         SELECT 1    
                         FROM ResumeExperiences RE WITH (NOLOCK)    
                         WHERE RE.ResumeID = @ResumeID )    
                         BEGIN    
                             INSERT INTO ResumeExperiences(ResumeID,CompanyID)    
                         VALUES(@ResumeID,@CompanyID);    
                             SET @ExperiencesID = IDENT_CURRENT('ResumeExperiences');    
                         END;    
                     ELSE    
                         BEGIN    
                        SET @ExperiencesID =    
                             (    
                                 SELECT TOP 1 ExperiencesID    
                                 FROM ResumeExperiences WITH (NOLOCK)    
                                 WHERE ResumeID = @ResumeID    
                             );    
                         END;    
  
    ----SELECT @ExperiencesID= ExperiencesID from ResumeExperiences With (NOLOCK) WHERE ResumeID =@ResumeID    
  
    IF(@CountryID=0 OR @CountryID IS NULL )    
  BEGIN    
   SET @CountryID=1    
  END     
    
IF EXISTS (SELECT 1 FROM CandidateMAster WIth(NOLOCk) WHERE CandidateID = @CandidateID)    
BEGIN    
  UPDATE [dbo].[CandidateMaster]    
    SET    FirstName = ISNULL (FirstName, (RTRIM(LTRIM(@FirstName)))),    
                        MiddleName = ISNULL(MiddleName,(RTRIM(LTRIM(@MiddleName)))),    
                        LastName = ISNULL (LastName ,(RTRIM(LTRIM(@LastName)))),     
                        Email = ISNULL(Email, RTRIM(LTRIM(LOWER(@Email)))),                            
                        ProfileUpdatedOn =  GETDATE(),     
                        Home = ISNULL(REPLACE(@Home, '-', ''),Home ),    
                        Mobile = ISNULL(REPLACE(@Mobile, '-', ''),Mobile ),                          
                        ModifiedBy = ISNULL(@CreatedOrModifiedBy,ModifiedBy ),    
                        ModifiedDate =  GETDATE(),    
            CountryID=ISNULL( @CountryID,CountryID)        
    WHERE CandidateID = @CandidateID    
END    
    
IF (@Email IS NOT NULL AND @Email <> '')   
   AND (@CandidateID IS NOT NULL AND @CandidateID > 0)  
BEGIN  
    IF NOT EXISTS (  
        SELECT 1  
     FROM CandidateMaster WITH (NOLOCK)  
        WHERE Email = @Email  
    )   
    BEGIN  
IF  NOT EXISTS (  
        SELECT 1  
        FROM CandidateAdditionalEmail WITH (NOLOCK)  
        WHERE CandidateID = @CandidateID AND AdditionalEmail = @Email  
    )  
 BEGIN  
  
        INSERT INTO CandidateAdditionalEmail (CandidateID, AdditionalEmail, CompanyID, LinkID)  
        VALUES (@CandidateID, @Email, @CompanyID, NULL)  
    
    END  
END  
END  
  
 
    SELECT @AddressID=AddressID     
     FROM CandidateContactTxn WITH(NOLOCK)    
      WHERE CandidateID = @CandidateID    
    
 IF(@ZIPCodeID = 0 OR @ZIPCodeID IS NULL)    
    BEGIN      
     SELECT TOP 1 @ZIPCodeID = ZIPCodeID FROM ZIPCodeMaster WITH (NOLOCK)     
           WHERE  ZIPCode = RTRIM(LTRIM(@ZIPCode))   
     AND CityID in (SElect CityID FROM CityMaster WITH (NOLOCK)   
                       WHERE StateID IN (Select StateID from StateMaster WITH (NOLOCK)   
                             WHERE CountryID =@CountryID ))  
    END    
         
  IF(@ZIPCodeID > 0 OR @ZIPCodeID IS NOT NULL )     
    BEGIN      
     IF NOT EXISTS (SELECT 1 FROM CandidateContactTxn WITH (NOLOCK)  WHERE CandidateID = @CandidateID)    
       BEGIN    
       INSERT INTO [dbo].[AddressMaster](Address1,Address2,ZIPCodeID,CompanyID)    
        VALUES ( RTRIM(LTRIM(@Address1)),RTRIM(LTRIM(@Address2)),@ZIPCodeID,@CompanyID)     
    
       SET @AddressID=IDENT_CURRENT('AddressMaster')   
      
       IF @AddressID > 0     
        BEGIN    
         INSERT INTO  CandidateContactTxn(AddressID,CandidateID,CompanyID )    
         VALUES(@AddressID,@CandidateID,@CompanyID )    
        END     
       END    
     ELSE    
      BEGIN    
       UPDATE [dbo].[AddressMaster]     
        SET Address1 = ISNULL(RTRIM(LTRIM(@Address1)), Address1  )    
         ,Address2 = ISNULL(RTRIM(LTRIM(@Address2)),Address2 )    
         ,ZIPCodeID = ISNULL(@ZIPCodeID,ZIPCodeID )    
         ,CompanyID=@CompanyID    
        WHERE  AddressID = @AddressID          
      END    
    END    
    
IF (@ExperienceDetailID IS NULL OR @ExperienceDetailID=0)    
  BEGIN    
   SELECT Top 1 @ExperienceDetailID=ExperienceDetailID FROM ExperienceDetail WITH(NOLOCK)    
    WHERE ExperiencesID=@ExperiencesID    
	ORDER BY ExperienceDetailID DESC
  END    


 IF(@ExperiencesID!=0)    
   BEGIN    
   IF(@ExperienceDetailID=0)    
    BEGIN    
     INSERT INTO [dbo].[ExperienceDetail]    
     (TotalYears    
     ,USExperience    
     ,Notes    
     ,ExperiencesID    
     ,CompanyID    
     )      
     VALUES     
     (@OverallExperience    
     ,Null    
     ,Null    
     ,@ExperiencesID    
     ,@CompanyID    
      )     
        
    END    
   ELSE --update    
    BEGIN    
     Update  [dbo].[ExperienceDetail]     
     SET TotalYears = @OverallExperience    
      ,USExperience =ISNULL(NULL,USExperience)    
      ,Notes =ISNULL(NULL,RTRIM(LTRIM(Notes)))    
      ,ExperiencesID =@ExperiencesID     
      ,CompanyID=@CompanyID    
      WHERE ExperienceDetailID=@ExperienceDetailID    
    
    END    
  END    
    
  IF(@ExperiencesID > 0)    
    BEGIN     
     IF NOT EXISTS(Select 1 from CandidateProfessionalExperienceDetails cpe WITH(NOLOCK)     
                            WHERE cpe.ExperiencesID = @ExperiencesID AND CompanyID=@CompanyID)    
        BEGIN    
   --INSER CANDIDATE PROFESSIONAL EXPERIENCE DETAILS    
        INSERT INTO [dbo].[CandidateProfessionalExperienceDetails]    
       ([AverageStay]    
       ,[GapPeriod]    
       ,[Achievements]    
       ,[LinkedInProfileUrl]    
       ,[Certification]    
       ,[ExperiencesID]    
       ,[CreatedBy]    
       ,[CreatedOrModifiedDate]    
       ,[CompanyID])    
       Values(NULL,    
       NULL,    
       NULL,    
       @LinkedInProfile,    
       Null,    
       @ExperiencesID,    
       55,    
       GetDATE(),    
       @CompanyID)    
    END    
    ELSE    
        BEGIN    
        UPDATE CandidateProfessionalExperienceDetails     
        SET AverageStay=ISNULL(NULL,AverageStay),    
        GapPeriod=ISNULL(NULL,GapPeriod),    
        Achievements=ISNULL(NULL,Achievements),    
        LinkedInProfileUrl=ISNULL(@LinkedInProfile,LinkedInProfileUrl),    
        Certification=ISNULL(NULL,Certification),    
        CreatedBy = ISNULL(55,CreatedBy),    
       CreatedOrModifiedDate=ISNULL(GETDATE(),CreatedOrModifiedDate)    
       WHERE ExperiencesID=@ExperiencesID    
       AND CompanyID=@CompanyID    
          
     END    
   END    
    
  IF @Summary IS NOT NULL OR @Summary<>0  
  BEGIN   
  Exec [USP_AI_IU_CandidateProfessionalSummaryDetails]  
        @ResumeSummary   = @Summary   
  ,@ExecutiveSummary   = null  
  ,@ManagementSummary   = null    
  ,@CandidateID               = @CandidateID  
  ,@UserID                       = @CreatedOrModifiedBy  
  ,@CompanyID               = @CompanyID  
  END   
    
  SET NOCOUNT OFF;    
  END TRY      
      
 BEGIN CATCH      
  EXEC dbo.Usperrorhandling      
 END CATCH;      
END

GO

