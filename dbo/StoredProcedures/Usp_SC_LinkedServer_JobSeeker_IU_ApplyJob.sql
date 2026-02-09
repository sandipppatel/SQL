CREATE PROCEDURE [dbo].[Usp_SC_LinkedServer_JobSeeker_IU_ApplyJob]            
-- =============================================              
-- Author  : Vishakha Thorave              
-- Create date : 23 NOV 2022              
-- Description : Register Job Seeker -  Quick Apply              
--Exec Usp_SC_JobSeeker_IU_ApplyJob 1,1,1,1,1,1              
--update : Added Serve Txn ON 20-12-2022 by Aravindhan              
--update: Included  @ReqTalentChannelID By Aravindhan.R on 05-Feb-2024             
            
-- =============================================              
@CandidateID INT = 0            
, @RequirementID INT = 0            
, @DisabilityID INT = 0            
, @VeteranDisclosureID INT = 0            
, @EthnicityID INT = 0            
, @HumanRaceID INT = 0            
, @GenderID INT = 0,        
 @FileName VARCHAR(300) = NULL,                
 @FileExtension VARCHAR(10) = NULL,                
 @FileType VARCHAR(255) = NULL,                
 @FileContent VARBINARY(MAX) = NULL,        
@ResumeID VARCHAR(36) = NULL,            
@ReqTalentChannelID INT = 0,            
@ServedAsTxnsJson NVARCHAR(MAX)            
            
AS            
BEGIN            
 SET NOCOUNT ON;            
 BEGIN TRY       
  
   DECLARE @ServedAsTxns TT_SC_GenericTypeTxn;            
          
  
   IF (@ServedAsTxnsJson IS NOT NULL)            
   BEGIN            
    INSERT INTO @ServedAsTxns            
     SELECT v.VeteranServeID  
  FROM VeteranServeMaster v  WITH (NOLOCK)
   JOIN dbo.Split(@ServedAsTxnsJson, ',') s  
   ON v.VeteranServeID = CAST(LTRIM(RTRIM(s.Id)) AS INT);            
   END;   
     
            
   DECLARE @SelectionID INT;            
            
   DECLARE @ActionID INT            
       ,@RoleID INT            
       ,@PriorityID INT = 0            
       ,@Flag INT = 0            
       ,@CompanyID INT = 1            
       ,@CreatedOrModifiedBy INT = NULL            
            
             
 select @CompanyID=CompanyID FROM Requirementmaster WITH(NOLOCK) WHERE RequirementID=@RequirementID        
    SET @ActionID = 2;--Prospective              
           
   IF (NOT EXISTS (SELECT            
      1            
     FROM Selection WITH (NOLOCK)            
     WHERE RequirementID = @RequirementID            
     AND CandidateID = @CandidateID)            
    )            
   BEGIN            
    INSERT INTO Selection (CandidateID,            
    RequirementID,            
    SelectionDate,            
    CompanyID,            
    PriorityID) --Added CompanyID by Drashti on 31st May 2017              
     VALUES (@CandidateID, @RequirementID, GETDATE(), @CompanyID, 1);    --Added CompanyID by Drashti on 31st May 2017              
            
    --SingleSelection               
    SET @SelectionID = IDENT_CURRENT('Selection');            
    INSERT INTO SingleSelection (SelectionID,            
    ActionID,            
    CompanyID) --Added CompanyID by Drashti on 31st May 2017              
     VALUES (@SelectionID, @ActionID, @CompanyID --Added CompanyID by Drashti on 31st May 2017               
     );            
    --MultipleSelection               
    INSERT INTO MultipleSelection (ActionTaken,            
    ActionTakenDate,            
    UserID,            
    SelectionID,            
    CompanyID --Added CompanyID by Drashti on 31st May 2017                                        
    )            
     VALUES (@ActionID, GETDATE(), 55,--SA Admin               
     @SelectionID, @CompanyID--Added CompanyID by Drashti on 31st May 2017                            
     );            
            
    DECLARE @MultipleSelectionID INT = 0            
        ,@ID INT = 0;            
    SET @MultipleSelectionID = IDENT_CURRENT('MultipleSelection');            
            
    --IF Candidate applies himself, make entry in this table                     
    IF NOT EXISTS (SELECT            
       1            
      FROM CandidateSelfApplied WITH (NOLOCK)            
      WHERE MultipleSelectionID = @MultipleSelectionID)            
    BEGIN            
    INSERT INTO CandidateSelfApplied (MultipleSelectionID, AppliedByCandidate, CreatedDate)            
      VALUES (@MultipleSelectionID, 1, GETDATE())            
    END            
            
    IF NOT EXISTS (SELECT            
       1        
      FROM ProspectiveTXN WITH (NOLOCK)            
      WHERE MultipleSelectionID = @MultipleSelectionID)            
     AND @ActionID = 2            
    BEGIN            
     INSERT INTO [dbo].[ProspectiveMaster] (ContractTypeID,            
     ProspectiveDistanceInMiles,            
     Amount,            
     PayRateID,            
     [Availability],            
     Comments,            
  CompanyID --Added by Drashti on 31st may 2017              
     )            
      VALUES (ISNULL((SELECT TOP 1 ContractTypeID FROM RequirementContractTypeTxn WITH (NOLOCK) WHERE RequirementID = @RequirementID ORDER BY RequirementContractTypeTxnId DESC), 1),             
       10.0, ISNULL((SELECT PayRateToCandidate FROM RequirementRate WITH (NOLOCK) WHERE RequirementID = @RequirementID), 0),            
       ISNULL((SELECT PayRateTypeID FROM RequirementRate WITH (NOLOCK) WHERE RequirementID = @RequirementID), 1),             
       NULL, NULL, @CompanyID--Added by Drashti on 31st may 2017              
      );            
     SET @ID = IDENT_CURRENT('ProspectiveMaster');            
     IF (@ID <> 0)            
     BEGIN            
      INSERT INTO [dbo].ProspectiveTXN (MultipleSelectionID,            
      ProspectiveID,            
      CompanyID--Added by Drashti on 31st may 2017              
      )            
       VALUES (@MultipleSelectionID, @ID, @CompanyID--Added by Drashti on 31st may 2017              
       );            
     END;            
    END;            
            
   END;            
          -----    
 IF(@FileContent IS NOT NULL)                
     BEGIN             
      INSERT INTO [dbo].SubmissionResume                
       (CandidateID,                
        [FileName],                
        FileExtension,                
        FileType,                
        FileContent,                
        CreatedBy,                
        CreatedDate,                
        ModifiedBy,                
        ModifiedDate,                
        CompanyID ,    
  LinkID    
      
       )                
      VALUES                
       (@CandidateID,                
        REPLACE(@FileName, ',', ''),                
        @FileExtension,                
        @FileType,                
        CAST(@FileContent AS VARBINARY(MAX)),                
        @CreatedOrModifiedBy,                
        GETDATE(),                
        @CreatedOrModifiedBy,                
        GETDATE(),                
        @CompanyID ,    
  @ResumeID    
      
       );                 
      --SET @ResumeID=ident_current('SubmissionResume');                 
     
  END;    
  --    
    
    
   IF @ResumeID IS NOT NULL            
    AND @SelectionID > 0            
    BEGIN            
     DECLARE @rID int=0            
    SELECT  @rid=ResumeID     
  fROM SubmissionResume WITH(NOLOCK) WHERE LinkId=@ResumeID            
    
     IF(@rid>0 AND @rID IS NOT NULL)            
      BEGIN            
       IF NOT EXISTS (SELECT            
          1            
         FROM SelectionResumeTxn WITH (NOLOCK)            
         WHERE SelectionID = @SelectionID)            
        BEGIN            
         INSERT INTO [dbo].SelectionResumeTxn (SelectionID, ResumeID)            
          VALUES (@SelectionID, @rid)            
        END            
       ELSE            
        BEGIN            
         UPDATE [dbo].SelectionResumeTxn            
         SET ResumeID = @rid            
         WHERE SelectionID = @SelectionID            
        END            
      END            
    END            
            
   IF NOT EXISTS (SELECT            
      1            
     FROM CandidateRequirementActivityTxn WITH (NOLOCK)            
     WHERE CandidateID = @CandidateID            
     AND RequirementID = @RequirementID            
     AND JobActivityTypeID = 1)            
   BEGIN            
    INSERT INTO CandidateRequirementActivityTxn (CandidateID            
    , RequirementID            
    , JobActivityTypeID            
    , JobActivityDate            
    , CompanyID)            
     VALUES (@CandidateID, @RequirementID, 1, GETDATE(), 1)            
   END            
            
   IF EXISTS(select 1 from DisabilityMaster WITH(NOLOCK) WHERE DisabilityID=@DisabilityID)            
   BEGIN            
   IF NOT EXISTS (SELECT            
      1            
     FROM CandidateVoluntaryDisclosureTxn WITH (NOLOCK)            
     WHERE CandidateID = @CandidateID)            
   BEGIN            
    INSERT INTO CandidateVoluntaryDisclosureTxn (CandidateID            
    , DisabilityID            
    , IsAuthorizeToDiscuss            
    , CompanyID            
    , VeteranDisclosureID)            
     VALUES (@CandidateID, @DisabilityID, 1, 1, @VeteranDisclosureID)            
   END            
   ELSE            
   BEGIN            
    UPDATE CandidateVoluntaryDisclosureTxn            
    SET DisabilityID = @DisabilityID            
       ,IsAuthorizeToDiscuss = 1            
       ,CompanyID = 1            
       ,VeteranDisclosureID = @VeteranDisclosureID            
    WHERE CandidateID = @CandidateID            
   END            
   END            
            
   IF  EXISTS(select 1 FROM HumanRaceMaster WITH(NOLOCK) WHERE HumanRaceID=@HumanRaceID)            
   BEGIN            
   IF NOT EXISTS (SELECT            
      1            
     FROM CandidateRaceTxn WITH (NOLOCK)            
     WHERE CandidateID = @CandidateID)            
     BEGIN            
      INSERT INTO CandidateRaceTxn (CandidateID,            
      HumanRaceID)            
       VALUES (@CandidateID, @HumanRaceID)            
     END            
   ELSE            
    BEGIN            
     UPDATE CandidateRaceTxn            
     SET HumanRaceID = @HumanRaceID            
     WHERE CandidateID = @CandidateID            
    END            
   END            
            
   IF EXISTS(select 1 FROM EthnicityMaster WITH(NOLOCK) WHERE EthnicityID=@EthnicityID)            
   BEGIN            
   IF NOT EXISTS (SELECT            
      1            
     FROM CandidateEthnicityTxn WITH (NOLOCK)            
     WHERE CandidateID = @CandidateID)            
   BEGIN            
    INSERT INTO CandidateEthnicityTxn (CandidateID,            
    EthnicityID)            
     VALUES (@CandidateID, @EthnicityID)            
   END            
   ELSE            
   BEGIN            
    UPDATE CandidateEthnicityTxn            
    SET EthnicityID = @EthnicityID            
    WHERE CandidateID = @CandidateID            
   END            
   END            
   IF EXISTS(select 1 from GenderMaster WITH(NOLOCK) WHERE GenderID=@GenderID)            
   BEGIN            
   IF NOT EXISTS (SELECT            
      1            
     FROM CandidateGenderTxn WITH (NOLOCK)            
     WHERE CandidateID = @CandidateID)            
   BEGIN            
    INSERT INTO CandidateGenderTxn (CandidateID,            
    GenderID)            
     VALUES (@CandidateID, @GenderID)            
   END            
   ELSE            
   BEGIN            
    UPDATE CandidateGenderTxn            
    SET GenderID = @GenderID            
    WHERE CandidateID = @CandidateID            
   END            
   END            
               
   -- DELETE FROM @ServedAsTxns WHERE Id IN(SELECT VeteranServeID FROM VeteranServeMaster)            
               
   IF @VeteranDisclosureID > 0            
    AND (@VeteranDisclosureID = 1            
    OR @VeteranDisclosureID = 2            
    OR @VeteranDisclosureID = 5)            
   BEGIN            
    --ServedAsTxns              
    DELETE FROM CandidateVeteranServeTxn            
    WHERE CandidateID = @CandidateID            
     AND VeteranServeID NOT IN (SELECT            
       Id            
      FROM @ServedAsTxns)            
            
    INSERT INTO CandidateVeteranServeTxn (CandidateID, VeteranServeID)            
     SELECT            
      @CandidateID            
        ,Id            
     FROM @ServedAsTxns            
     WHERE Id NOT IN (SELECT            
       VeteranServeID            
      FROM CandidateVeteranServeTxn            
      WHERE CandidateID = @CandidateID)            
                  
          
    
  
   END            
   SELECT            
    @CandidateID AS CandidateID            
            
 END TRY            
 BEGIN CATCH            
  EXEC uspErrorHandling;            
 END CATCH;            
 SET NOCOUNT OFF;            
END;

GO

