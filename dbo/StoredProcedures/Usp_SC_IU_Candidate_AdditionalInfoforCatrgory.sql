 CREATE PROCEDURE[dbo].[Usp_SC_IU_Candidate_AdditionalInfoforCatrgory]                      
-- =============================================================================                      
-- Author  : Vishakha Thorave                      
-- Create date : 11/10/2024                      
-- Description : Insert Category info for candidate addition info tab of category section              
            
-- Updated By: Hrishikesh Nangare                                               
 -- Updated On: 26/12/2025                                                
 -- Description: added update statement for CandidateTypeTxn.              
      
 -- Updated By: Abhishek Thakur                                             
 -- Updated On: 08/August/2025                                              
 -- Description: added Program Team Note  for candidate addition info tab
-- =============================================================================                      
@CandidateID AS INT = 0,                           
@UserID AS INT = 0,                          
@EmployeeSID AS INT = 0,                               
@IsAccomodationRequired BIT = 0,                                 
@AccomodationNote AS VARCHAR(MAX) = NULL,                               
@CategoryTypeNote AS VARCHAR(MAX) = NULL,                             
@CategorySubTypeNote AS VARCHAR(MAX) = NULL,                              
@CategoryTypeIds AS VARCHAR(250) = NULL,                              
@CategorySubTypeIds AS VARCHAR(250) = NULL,                        
@HrNotes AS VARCHAR(250) = NULL,                        
@Notes AS VARCHAR(250) = NULL,                  
@ProgramTeamNotes VARCHAR(1000) = NULL,          
@IsIntakeCompleted AS BIT = 0,                         
@IntakerName AS VARCHAR(250) = NULL,                        
@IntakeDate DATETIME = NULL,                        
@CandiateSupportContactID INT = 0,                         
@SupportPersonName VARCHAR(150) = NULL,                        
@SupportPersonEmail VARCHAR(255) = NULL,                         
@SupportPersonPhone VARCHAR(15) = NULL,                         
@IncludeInMeetings BIT = 0,                        
@CandidatePrimaryPOCTxnID INT = 0,                           
@PrimaryPOCUserID INT = 0,                      
@CandidateRatingIDV INT = 0,                      
@CandidateRatingIDW INT = 0,                      
@SkillTypeID INT = 0,                      
@SkillSubTypeIDV INT = 0,                       
@SkillSubTypeIDW INT = 0,                       
@SkillLevelIDV INT = 0,                      
@SkillLevelIDW INT = 0,                      
@SkillAssessmentsATTACH CandidateSkillAssessment READONLY                      
AS                      
BEGIN                      
    BEGIN TRY                      
        SET NOCOUNT ON;                      
                    
        -- Handling Employee SID Update                      
        IF (@EmployeeSID > 0)                      
        BEGIN                      
            UPDATE CandidateMaster                      
            SET EmployeeSID = @EmployeeSID                      
            WHERE CandidateID = @CandidateID                      
        END                      
                    
        -- Accommodation Handling                      
        IF NOT EXISTS (SELECT 1 FROM CandidateAccomodationTxn WITH(NOLOCK) WHERE CandidateID = @CandidateID)                      
        AND (@AccomodationNote IS NOT NULL AND LTRIM(RTRIM(@AccomodationNote)) <> '')                      
        BEGIN                      
            INSERT INTO CandidateAccomodationTxn                      
   (CandidateID,                   
   IsAccomodationRequired,                   
   CandidateNotes,                   
   CreatedDate,                   
   CreatedBy,                   
   IsActive)                      
     VALUES                      
   (@CandidateID,                   
   @IsAccomodationRequired,                   
   @AccomodationNote,                   
   GETDATE(),                   
   @UserID,                   
   1)                      
        END                      
        ELSE IF EXISTS (SELECT 1 FROM CandidateAccomodationTxn WITH(NOLOCK) WHERE CandidateID = @CandidateID)                      
        AND ((@IsAccomodationRequired = 1 AND @AccomodationNote IS NOT NULL AND LTRIM(RTRIM(@AccomodationNote)) <> '')                   
  OR (@IsAccomodationRequired = 0))                      
        BEGIN                      
            UPDATE CandidateAccomodationTxn                      
            SET CandidateNotes = @AccomodationNote,                      
            IsAccomodationRequired = @IsAccomodationRequired,                      
            ModifiedDate = GETDATE(),                      
            ModifiedBy = @UserID,                      
            IsActive = CASE WHEN @IsAccomodationRequired = 1 THEN 1 ELSE 0 END                      
            WHERE CandidateID = @CandidateID                      
        END                      
                    
        -- Category Type Handling                      
    --    IF (@CategoryTypeIds IS NOT NULL)                 
    --    BEGIN                      
    --        INSERT INTO CandidateTypeTxn                      
    --(CandidateId,                   
    --CandidateNotes,                   
    --CandidateTypeId)                      
    --  SELECT                   
    --@CandidateID,                   
    --@CategoryTypeNote,                   
    --TRIM(Value) FROM STRING_SPLIT(@CategoryTypeIds, ',')                      
    --  WHERE NOT EXISTS (SELECT 1 FROM CandidateTypeTxn WHERE CandidateId = @CandidateID AND CandidateTypeId = TRIM(Value));                   
                     
    --        DELETE FROM CandidateTypeTxn                      
    --        WHERE CandidateId = @CandidateID                      
    --        AND CandidateTypeId NOT IN (SELECT TRIM(Value) FROM STRING_SPLIT(@CategoryTypeIds, ','));                      
    --    END                 
  IF (@CategoryTypeIds IS NOT NULL)                      
  BEGIN               
   -- 1. UPDATE Notes for existing CandidateTypeId values            
   UPDATE CandidateTypeTxn            
   SET CandidateNotes = @CategoryTypeNote            
   WHERE CandidateId = @CandidateID            
   AND CandidateTypeId IN (            
    SELECT TRIM(Value) FROM STRING_SPLIT(@CategoryTypeIds, ',')            
   );            
            
   -- 2. INSERT new CandidateTypeId values that do not already exist            
   INSERT INTO CandidateTypeTxn (            
    CandidateId,                   
    CandidateNotes,                   
    CandidateTypeId            
   )            
   SELECT             
    @CandidateID,                   
    @CategoryTypeNote,                   
    TRIM(Value)            
   FROM STRING_SPLIT(@CategoryTypeIds, ',')                      
   WHERE NOT EXISTS (            
    SELECT 1             
    FROM CandidateTypeTxn             
    WHERE CandidateId = @CandidateID             
    AND CandidateTypeId = TRIM(Value)            
   );            
            
   -- 3. DELETE CandidateTypeId entries that are no longer selected            
   DELETE FROM CandidateTypeTxn                      
   WHERE CandidateId = @CandidateID                      
   AND CandidateTypeId NOT IN (            
    SELECT TRIM(Value)             
    FROM STRING_SPLIT(@CategoryTypeIds, ',')            
   );                      
  END            
            
  -- add table CandidateVerificationLogTxn                 
  IF EXISTS                  
        (                  
            SELECT 1                  
            FROM CandidateTypeTxn WITH (NOLOCK)                  
            WHERE CandidateId = @CandidateId                  
        )                                      
        BEGIN                
            IF @CategoryTypeIds IS not NULL                
   BEGIN                
    INSERT INTO CandidateVerificationLogTxn                
     (CandidateId,               
     IsVerified,                  
     VerifiedDate,                  
     VerifiedBy,                  
     CandidateTypeTxnId                  
     )                  
     VALUES                  
     (@CandidateId,                  
     1,                  
     GETDATE(),                  
     @UserID,           
     @CategoryTypeIds                  
     );                 
            END;                  
  Else                 
  BEGIN                
   INSERT INTO CandidateVerificationLogTxn                
                (CandidateId,                  
                IsVerified,                  
                VerifiedDate,                  
                VerifiedBy,                  
                CandidateTypeTxnId                  
                )                  
                VALUES                  
                (@CandidateId,                  
                0,  -- not verified                
                GETDATE(),                  
                @UserID,                  
                '0'  -- no category selected                
                );                 
            END;                 
  END;                
                    
        -- Category SubType Handling                     
  DECLARE @disbilities VARCHAR(10)                  
                    
  SELECT @disbilities=KeyValue FROM  AppConfig WITH(NOLOCK) WHERE KeyText='Candidate.Category.Disabilities'                    
                  
  IF (@CategorySubTypeIds IS NOT NULL AND EXISTS (SELECT 1 FROM STRING_SPLIT(@CategoryTypeIds, ',') WHERE TRIM(Value) = @disbilities))  --disabilities                    
  BEGIN                      
   INSERT INTO CandidateSubTypeTxn                      
    (CandidateID,                   
 IsActive,                   
    CreatedDate,                   
    CreatedBy,                   
    CandidateSubTypeMasterID)                      
   SELECT                   
    @CandidateID,                   
    1,                  
    GETDATE(),                   
    @UserID,                   
    TRIM(Value) FROM STRING_SPLIT(@CategorySubTypeIds, ',')                    
   WHERE NOT EXISTS (SELECT 1 FROM CandidateSubTypeTxn WHERE CandidateId = @CandidateID AND CandidateSubTypeMasterID = TRIM(Value));                 
   DELETE FROM CandidateSubTypeTxn                      
   WHERE CandidateId = @CandidateID                      
   AND CandidateSubTypeMasterID NOT IN (SELECT TRIM(Value) FROM STRING_SPLIT(@CategorySubTypeIds, ','));                      
  END                      
  ELSE                    
  BEGIN                    
   DELETE FROM CandidateSubTypeTxn WHERE CandidateId = @CandidateID                      
  END                    
                    
        -- Intake Information Handling                      
  IF @IsIntakeCompleted = 1 AND @CandidateID > 0 AND NOT EXISTS (SELECT 1 FROM CandidateIntakeTxn WITH(NOLOCK) WHERE CandidateID = @CandidateID)                      
  BEGIN                      
   INSERT INTO CandidateIntakeTxn                      
    (CandidateID,                   
    IsIntakeCompleted,                   
    IntakerName,                   
    IntakeDate,                   
    CreatedBy,                   
    CreatedDate)                      
   VALUES                      
    (@CandidateID,                   
    @IsIntakeCompleted,                   
    @IntakerName,                   
    @IntakeDate,                   
    @UserID,                   
    GETDATE())                      
  END                      
        ELSE                      
        BEGIN                      
            UPDATE CandidateIntakeTxn                      
            SET IsIntakeCompleted = @IsIntakeCompleted,                      
            IntakerName = @IntakerName,                      
            IntakeDate = @IntakeDate,                      
            ModifiedBy = @UserID,                      
            ModifiedDate = GETDATE()                      
            WHERE CandidateID = @CandidateID                      
        END                      
                    
        -- Candidate Notes                      
        IF (@Notes <> '' AND @Notes IS NOT NULL)                      
        AND NOT EXISTS (SELECT 1 FROM CandidateNotes WITH(NOLOCK) WHERE CandidateID = @CandidateID AND CreatedBy = @UserID AND Notes = @Notes)                      
        BEGIN                      
            INSERT INTO CandidateNotes                      
    (CandidateID,                   
    Notes,                   
    CreatedDate,                   
    CreatedBy)                      
            VALUES                   
    (@CandidateID,                   
    @Notes,                   
    GETDATE(),                  
    @UserID);                      
        END                      
                    
        -- HR Notes                      
        IF (@HrNotes <> '' AND @HrNotes IS NOT NULL)                      
        AND NOT EXISTS (SELECT 1 FROM CandidateHRNotes WITH(NOLOCK) WHERE CandidateID = @CandidateID AND CreatedBy = @UserID AND HRNotes = @HrNotes)                      
        BEGIN                      
            INSERT INTO CandidateHRNotes                      
    (CandidateID,                   
    HRNotes,                   
    CreatedBy)                      
            VALUES                   
    (@CandidateID,                  
    @HrNotes,                   
    @UserID);                      
        END               
  -- Program Team Notes          
         IF (@ProgramTeamNotes IS NOT NULL AND LTRIM(RTRIM(@ProgramTeamNotes)) <> '') AND NOT EXISTS (          
          SELECT 1    FROM CandidateProgramTeamNotes WITH(NOLOCK)  WHERE CandidateID = @CandidateID           
         AND CreatedBy = @UserID           
        AND ProgramTeamNotes = @ProgramTeamNotes )          
        BEGIN          
            INSERT INTO CandidateProgramTeamNotes          
                (CandidateID, ProgramTeamNotes, CreatedBy, CreatedDateTime)          
            VALUES          
                (@CandidateID, @ProgramTeamNotes, @UserID, GETDATE());          
        END          
        -- Support Contact Information                      
        IF (ISNULL(@CandiateSupportContactID, 0) > 0 AND ISNULL(@CandidateID, 0) > 0)                      
        BEGIN                      
            UPDATE CandidateSupportContact                      
            SET SupportPersonName = @SupportPersonName,                      
            SupportPersonEmail = @SupportPersonEmail,                      
            SupportPersonPhone = @SupportPersonPhone,                      
            IncludeInMeetings = @IncludeInMeetings,                      
            ModifiedBy = @UserID,                      
            ModifiedDate = GETDATE()                      
            WHERE CandiateSupportContactID = @CandiateSupportContactID                      
            AND CandidateID = @CandidateID                      
        END                      
        ELSE                      
        BEGIN                      
            INSERT INTO CandidateSupportContact                      
                (CandidateID,                   
                SupportPersonName,                   
                SupportPersonEmail,                   
                SupportPersonPhone,                   
                IncludeInMeetings,                   
                CreatedBy,                   
                CreatedDate)                      
                        VALUES                   
                (@CandidateID,                   
                @SupportPersonName,                   
                @SupportPersonEmail,                   
                @SupportPersonPhone,                   
                @IncludeInMeetings,                   
                @UserID,                   
                GETDATE())                      
        END                      
                    
        -- Primary POC Handling                      
        SELECT                   
   @CandidatePrimaryPOCTxnID = CandidatePrimaryPOCTxnID                      
       FROM CandidatePrimaryPOCTxn          
        WHERE CandidateId = @CandidateID                      
                    
        IF (ISNULL(@CandidatePrimaryPOCTxnID, 0) > 0 AND ISNULL(@CandidateID, 0) > 0)                      
        BEGIN                      
            UPDATE CandidatePrimaryPOCTxn                      
            SET PrimaryPOCUserID = @PrimaryPOCUserID,                      
            ModifiedBy = @UserID,                      
            ModifiedDate = GETDATE()                      
            WHERE CandidatePrimaryPOCTxnID = @CandidatePrimaryPOCTxnID                      
   AND CandidateID = @CandidateID                      
        END                      
     ELSE                      
        BEGIN                      
            INSERT INTO CandidatePrimaryPOCTxn                      
    (CandidateID,                   
    PrimaryPOCUserID,                   
    CreatedBy,                   
    CreatedDate)                      
            VALUES                   
    (@CandidateID,                   
    @PrimaryPOCUserID,                   
    @UserID,                   
    GETDATE())                      
        END                      
                    
        -- Candidate Rating Handling (V & W Levels)                      
        -- Insert or update ratings based on conditions                   
                    
                     
 IF(@SkillSubTypeIDV>0 and @SkillLevelIDV>0 and  @UserID > 0)         
  BEGIN                 
   IF NOT EXISTS(SELECT 1 FROM CandidateRating WITH(NOLOCK) WHERE SkillSubTypeID=@SkillSubTypeIDV               
    AND CandidateID=@CandidateID)              
    BEGIN              
     INSERT INTO [dbo].[CandidateRating]                    
      (CandidateID                    
      ,SkillTypeID                    
      ,SkillLevelID                    
      ,Comment                    
      ,UserID                    
      ,CreatedDate                    
      ,SkillSubTypeID)                      
     VALUES                     
      (@CandidateID                    
      ,@SkillTypeID                    
      ,@SkillLevelIDV                    
      ,null                    
      ,@UserID                    
      ,GETDATE()                    
      ,@SkillSubTypeIDV)                   
   END              
   ELSE              
    BEGIN              
     UPDATE [CandidateRating] SET               
      SkillTypeID=@SkillTypeID                    
      ,SkillLevelID=@SkillLevelIDV                    
      ,UserID=@UserID          
      ,CreatedDate =GETDATE()                   
      ,SkillSubTypeID=@SkillSubTypeIDV              
     WHERE SkillSubTypeID=@SkillSubTypeIDV               
     AND CandidateID=@CandidateID              
    END              
  END                    
 ELSE              
  BEGIN                    
   Delete [dbo].[CandidateRating] WHERE SkillSubTypeID=@SkillSubTypeIDV               
    AND CandidateID=@CandidateID              
  END                    
                    
                   
 IF(@SkillSubTypeIDW>0 and @SkillLevelIDW>0 and  @UserID > 0)                      
  BEGIN                
   IF NOT EXISTS(SELECT 1 FROM CandidateRating WITH(NOLOCK) WHERE SkillSubTypeID=@SkillSubTypeIDW               
    AND CandidateID=@CandidateID)              
    BEGIN              
     INSERT INTO [dbo].[CandidateRating]              
      (CandidateID                    
      ,SkillTypeID                    
     ,SkillLevelID                    
      ,Comment                    
      ,UserID                    
      ,CreatedDate                    
      ,SkillSubTypeID)                      
     VALUES                     
      (@CandidateID                    
      ,@SkillTypeID                    
      ,@SkillLevelIDW                    
      ,null                   
      ,@UserID                    
      ,GETDATE()                    
      ,@SkillSubTypeIDW)                          
    END                    
   ELSE                    
    BEGIN              
     Update  [dbo].[CandidateRating]                     
     SET CandidateID =@CandidateID                    
      ,SkillTypeID=@SkillTypeID                    
      ,SkillLevelID=@SkillLevelIDW                    
      ,Comment=null                    
      ,UserID=@UserID                    
      ,CreatedDate=GETDATE()                    
      ,SkillSubTypeID = @SkillSubTypeIDW                    
     WHERE SkillSubTypeID=@SkillSubTypeIDW               
    AND CandidateID=@CandidateID                           
     END                    
  END              
 ELSE                    
  BEGIN                    
   Delete [dbo].[CandidateRating] WHERE SkillSubTypeID=@SkillSubTypeIDW               
    AND CandidateID=@CandidateID                  
  END                    
                   
 -- Skill Assessments Attachments                      
 IF (SELECT TOP 1 FileContent FROM @SkillAssessmentsATTACH) IS NOT NULL                      
 BEGIN                      
  INSERT INTO CandidateSkillAssessmentTxn                      
  (CandidateID, SkillTypeID, FileName, FileContent, FileType, FileExtention, CreatedDate, CreatedBy, IsActive)                      
  SELECT @CandidateID, @SkillTypeID, FileName, FileContent, FileType, FileExtention, GETDATE(), @UserID, 1                      
  FROM @SkillAssessmentsATTACH;                      
 END                      
                    
        SET NOCOUNT OFF;                      
    END TRY                      
                    
    BEGIN CATCH                      
        EXEC uspErrorHandling;                      
    END CATCH;                      
END

GO

