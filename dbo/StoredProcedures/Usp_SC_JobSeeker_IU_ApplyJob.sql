CREATE PROCEDURE [Usp_SC_JobSeeker_IU_ApplyJob]   
-- =============================================            
-- Author  : Vishakha Thorave            
-- Create date : 23 NOV 2022            
-- Description : Register Job Seeker -  Quick Apply            
--Exec Usp_SC_JobSeeker_IU_ApplyJob 1250959,47417,2,2,1,2,1,null,null,null,null,105174            
--update : Added Serve Txn ON 20-12-2022 by Aravindhan            
--update: Included  @ReqTalentChannelID By Aravindhan.R on 05-Feb-2024            
-- =============================================    
-- Change History     
-- No  Date   Author    Desc    
-- 1  6 MAY 2025  Vaibhavi Raval  Set AutoUser to 55 and ActionID = 2 for both SP/SA apply  
-- =============================================         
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
@ResumeID INT = 0,        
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
    SELECT        
     Id        
    FROM dbo.Split(',', @ServedAsTxnsJson);        
  END;        
        
  DECLARE @SelectionID INT;        
  DECLARE @ActionID INT = 2 -- Prospective    
      ,@RoleID INT        
      ,@PriorityID INT = 0        
      ,@Flag INT = 0        
      ,@CompanyID INT = 1        
      ,@CreatedOrModifiedBy INT = 55 -- SP/SA - Autocreate User       
        
 SELECT @CompanyID=CompanyID FROM RequirementMAster WITH(NOLOCK) WHERE RequirementID=@RequirementID    
    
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
    VALUES (@ActionID, GETDATE(), @CreatedOrModifiedBy,             
    @SelectionID, @CompanyID--Added CompanyID by Drashti on 31st May 2017                          
    );        
        
   DECLARE @MultipleSelectionID INT = 0        
       ,@ID INT = 0;        
   SET @MultipleSelectionID = IDENT_CURRENT('MultipleSelection');        
  
   IF NOT EXISTS    
            (    
             SELECT 1    
             FROM CandidateSelfApplied WITH (NOLOCK)    
             WHERE MultipleSelectionID = @MultipleSelectionID    
            )    
            BEGIN    
             INSERT INTO CandidateSelfApplied    
             (                MultipleSelectionID,    
              AppliedByCandidate,    
              CreatedDate    
             )    
             VALUES    
             (    
              @MultipleSelectionID,                  1,    
              GETDATE()    
             )    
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
    CompanyID)        
     VALUES (ISNULL((SELECT TOP 1 ContractTypeID FROM RequirementContractTypeTxn WITH (NOLOCK) WHERE RequirementID = @RequirementID ORDER BY RequirementContractTypeTxnId DESC), 5), 10.0, ISNULL((SELECT PayRateToCandidate FROM RequirementRate WITH (NOLOCK)
  
    
      
 WHERE RequirementID = @RequirementID), 0), ISNULL((SELECT PayRateTypeID FROM RequirementRate WITH (NOLOCK) WHERE RequirementID = @RequirementID), 1), NULL, NULL, @CompanyID--Added by Drashti on 31st may 2017            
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
        
  IF (@FileContent IS NOT NULL        
   AND @ResumeID = 0)        
  BEGIN        
   INSERT INTO [dbo].SubmissionResume (CandidateID,        
   [FileName],        
   FileExtension,        
   FileType,        
   FileContent,        
   CreatedBy,        
   CreatedDate,        
   ModifiedBy,        
   ModifiedDate,        
   CompanyID--Added by Drashti on 31st may 2017            
   )        
    VALUES (@CandidateID, REPLACE(@FileName, ',', ''), @FileExtension, @FileType, CAST(@FileContent AS VARBINARY(MAX)), @CreatedOrModifiedBy, GETDATE(), @CreatedOrModifiedBy, GETDATE(), @CompanyID--Added by Drashti on 31st may 2017                
    );        
   SET @ResumeID = IDENT_CURRENT('SubmissionResume');        
  END;        
        
        
  IF @ResumeID > 0        
   AND @SelectionID > 0        
  BEGIN        
   IF NOT EXISTS (SELECT        
      1        
     FROM SelectionResumeTxn WITH (NOLOCK)        
     WHERE SelectionID = @SelectionID)        
   BEGIN        
    INSERT INTO [dbo].SelectionResumeTxn (SelectionID,        
    ResumeID)        
     VALUES (@SelectionID, @ResumeID)        
   END        
   ELSE        
   BEGIN        
    UPDATE [dbo].SelectionResumeTxn        
    SET ResumeID = @ResumeID        
    WHERE SelectionID = @SelectionID        
        
   END        
  END        
        
  IF NOT EXISTS (SELECT        
     1        
    FROM CandidateRequirementActivityTxn  WITH(NOLOCK)      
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
        
  IF NOT EXISTS (SELECT        
     1        
    FROM CandidateVoluntaryDisclosureTxn  WITH(NOLOCK)      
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
        
  IF NOT EXISTS (SELECT        
     1        
    FROM CandidateRaceTxn WITH (NOLOCK)        
    WHERE CandidateID = @CandidateID)        
  BEGIN        
   INSERT INTO CandidateRaceTxn (CandidateID, HumanRaceID)        
    VALUES (@CandidateID, @HumanRaceID)        
  END        
  ELSE        
  BEGIN        
   UPDATE CandidateRaceTxn        
   SET HumanRaceID = @HumanRaceID        
   WHERE CandidateID = @CandidateID        
  END        
        
  IF NOT EXISTS (SELECT        
     1        
    FROM CandidateEthnicityTxn WITH (NOLOCK)        
    WHERE CandidateID = @CandidateID)        
  BEGIN        
   INSERT INTO CandidateEthnicityTxn (CandidateID, EthnicityID)        
    VALUES (@CandidateID, @EthnicityID)        
  END        
  ELSE        
  BEGIN        
   UPDATE CandidateEthnicityTxn        
   SET EthnicityID = @EthnicityID        
   WHERE CandidateID = @CandidateID        
  END        
        
  IF NOT EXISTS (SELECT        
     1        
    FROM CandidateGenderTxn WITH (NOLOCK)        
    WHERE CandidateID = @CandidateID)        
  BEGIN        
   INSERT INTO CandidateGenderTxn (CandidateID, GenderID)        
    VALUES (@CandidateID, @GenderID)        
  END        
  ELSE        
  BEGIN        
   UPDATE CandidateGenderTxn        
   SET GenderID = @GenderID        
   WHERE CandidateID = @CandidateID        
  END        
        
        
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
     FROM CandidateVeteranServeTxn WITH (NOLOCK)        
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

