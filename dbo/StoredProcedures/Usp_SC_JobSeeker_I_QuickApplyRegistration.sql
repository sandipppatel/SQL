CREATE PROCEDURE [dbo].[Usp_SC_JobSeeker_I_QuickApplyRegistration]            
-- =============================================              
-- Author  : Aravindhan              
-- Create date : 15 NOV 2022              
-- Description : Register Job Seeker -  Quick Apply              
              
----------------------------------------------------------------------------------------------------              
/*              
Update History :-              
----------------------------------------------------------------------------------------------------              
SrNo.     UpdatedDate                    UpdatedBy                     Description              
-----------------------------------------------------------------------------------------------------------              
1.        07-Aug 2023     Aravindhan        Candidate Code Feature Added              
2.        17-Aug-2023     Aravindhan  Added script for inserting SelfApplied               
3.        13-Dec-2023     Aravindhan  Removed line break in Tablename               
4.    22-Apr-2025     Srishti Gaur  Added ProfileUpdatedon               
5.        6-May-2025      Vaibhavi Raval Moved to Assessment when quick apply from job details page      
-- =============================================              
*/              
 @FirstName VARCHAR(50)              
,@LastName VARCHAR(50)              
,@Email VARCHAR(255)              
,@Password NVARCHAR(200)              
,@CountryID INT              
,@CandidateSourceMasterID INT=12              
,@DisabilityID INT = 0              
,@VeteranDisclosureID INT = 0              
,@EthnicityID INT = 0              
,@HumanRaceID INT = 0              
,@GenderID INT = 0              
--,@VeteranServeID INT= 0              
,@ServedAsTxns TT_SC_GenericTypeTxn READONLY              
,@RequirementID INT =0              
,@CompanyID INT = 1              
,@AppliedByCandidate INT = 1              
,@Flag INT = 0              
,@CreatedOrModifiedBy INT = 0              
 ,@ResumeContent VARCHAR(MAX) = NULL              
 ,@FileName VARCHAR(300) = NULL,              
 @FileExtension VARCHAR(10) = NULL,              
 @FileType VARCHAR(255) = NULL,              
 @FileContent VARCHAR(MAX) = NULL,              
 @ResumeID int = 0,              
 @ResumeLabel  VARCHAR(100) = NULL              
 ,@PasswordHashEncoded NVARCHAR(4000) = NULL              
,@Salt AS VARBINARY(32) = NULL              
AS              
BEGIN              
 SET NOCOUNT ON;                  
    BEGIN TRY                
  DECLARE @CandidateID INT=0      
   SELECT @CompanyID=CompanyID FROM RequirementMAster WITH(NOLOCK) WHERE RequirementID=@RequirementID      
    
  IF NOT EXISTS(SELECT 1 FROM CandidateMaster WITH(NOLOCK) WHERE Email=@Email)              
   BEGIN              
    INSERT INTO CandidateMaster(FirstName,LastName,Email,Password,CountryID,CandidateSourceMasterID,IsRAR,CreatedBy,CreatedDate,PasswordHashEncoded,Salt,CompanyID,ProfileUpdatedOn)              
    VALUES(@FirstName,@LastName,@Email,@Password,@CountryID,@CandidateSourceMasterID,0,55,GETDATE(),@PasswordHashEncoded,@Salt,@CompanyID,GETDATE())              
    SET @CandidateID = IDENT_CURRENT('CandidateMaster')              
            IF EXISTS ( SELECT 1   
   FROM CandidateMaster WITH (NOLOCK)  
   WHERE CandidateID = @CandidateID  
     AND ISNULL(CandidateCode, '') = ''  
  )           
            BEGIN       
   -- START: Candidate Code               
            DECLARE @FL CHAR(1)              
                   ,@LL CHAR(1)              
                   ,@Code VARCHAR(100)            
                ,@L INT = 0;   
            IF @FirstName IS NOT NULL              
                AND @FirstName <> ''  
    BEGIN              
                 SET @FL = UPPER((SELECT SUBSTRING(RTRIM(LTRIM(@FirstName)), 0, 2)));              
             END;              
            IF @LastName IS NOT NULL              
                AND @LastName <> ''              
             BEGIN           
      SET @LL = UPPER((SELECT SUBSTRING(RTRIM(LTRIM(@LastName)), 0, 2))              
                 );              
             END;              
              
   SET @L =CASE WHEN @CandidateID <> 0 THEN (SELECT LEN(@CandidateID))   
     ELSE 0              
             END;              
              
            SET @Code = (SELECT (@FL + SUBSTRING(CONVERT(VARCHAR(255), NEWID()), 0, (8 - @L)) + @LL) + CAST(@CandidateID AS VARCHAR));              
            IF EXISTS (SELECT 1              
                    FROM CandidateMaster WITH (NOLOCK)              
                    WHERE CandidateCode = @Code)              
             BEGIN              
                 SET @Code = (SELECT              
                        (@FL + SUBSTRING(CONVERT(VARCHAR(255), NEWID()), 0, (8 - @L))+ @LL) + CAST(@CandidateID AS VARCHAR));              
              END;              
                     
                 UPDATE [dbo].[CandidateMaster]              
                 SET CandidateCode = @Code              
                 WHERE CandidateID = @CandidateID;              
             END;              
            -- END: Candidate Code              
              
    IF @CandidateID > 0              
     BEGIN              
      INSERT INTO CandidateVoluntaryDisclosureTxn(CandidateID,DisabilityID,IsAuthorizeToDiscuss,CompanyID,VeteranDisclosureID)              
      VALUES(@CandidateID,@DisabilityID,1,@CompanyID,@VeteranDisclosureID)              
              
      INSERT INTO CandidateRaceTxn(CandidateID,HumanRaceID)              
      VALUES(@CandidateID,@HumanRaceID)              
              
      INSERT INTO CandidateEthnicityTxn(CandidateID,EthnicityID)              
      VALUES(@CandidateID,@EthnicityID)              
              
      INSERT INTO CandidateGenderTxn(CandidateID,GenderID)              
      VALUES(@CandidateID,@GenderID)              
              
      IF @VeteranDisclosureID > 0 AND (@VeteranDisclosureID = 1 OR @VeteranDisclosureID = 2 OR @VeteranDisclosureID = 5)              
      BEGIN              
      --ServedAsTxns              
      DELETE FROM CandidateVeteranServeTxn WHERE CandidateID=@CandidateID              
      AND VeteranServeID NOT IN(SELECT ID  FROM @ServedAsTxns)              
              
      INSERT INTO CandidateVeteranServeTxn(CandidateID,VeteranServeID)              
      SELECT @CandidateID,ID FROM @ServedAsTxns              
      WHERE ID NOT IN(SELECT VeteranServeID FROM CandidateVeteranServeTxn WHERE CandidateID=@CandidateID)              
              
      END              
      --INSERT INTO CandidateVeteranServeTxn(CandidateID, VeteranServeID)              
      --VALUES(@CandidateID,@VeteranServeID)               
                    
 ------ Job Apply Scripts------              
               
   DECLARE @SelectionID INT;              
   DECLARE @ActionID INT = 1, @RoleID INT, @UserID INT = 55;              
                    
              IF(not EXISTS(SELECT 1 FROM Selection WITH (NOLOCK) WHERE RequirementID = @RequirementID AND CandidateID = @CandidateID))              
     BEGIN              
                       --BEGIN TRANSACTION;              
                                             --Selection               
       INSERT INTO Selection              
                   (CandidateID,              
                    RequirementID,              
                    SelectionDate,              
                    CompanyID,              
                    PriorityID              
                   ) --Added CompanyID by Drashti on 31st May 2017              
     VALUES              
                   (@CandidateID,              
                    @RequirementID,              
                    GETDATE(),              
                    @CompanyID,              
                    1              
                   );    --Added CompanyID by Drashti on 31st May 2017              
                       --SingleSelection               
      SET @SelectionID = IDENT_CURRENT('Selection');              
     INSERT INTO SingleSelection              
       (SelectionID,              
        ActionID,              
        CompanyID              
       ) --Added CompanyID by Drashti on 31st May 2017              
       VALUES              
       (@SelectionID,              
        @ActionID,              
        @CompanyID --Added CompanyID by Drashti on 31st May 2017               
       );                      
      --MultipleSelection               
      INSERT INTO MultipleSelection              
       (ActionTaken,              
        ActionTakenDate,              
        UserID,              
        SelectionID,              
        CompanyID --Added CompanyID by Drashti on 31st May 2017                                        
       )               
       VALUES              
       (@ActionID,              
       GETDATE(),              
        @UserID,              
        @SelectionID,              
        @CompanyID--Added CompanyID by Drashti on 31st May 2017                            
       );                                               
    DECLARE @MultipleSelectionID INT= 0;        
       SET @MultipleSelectionID = IDENT_CURRENT('MultipleSelection');      
      
      -- IF Candidate applies himself, make entry in this table - CAB 7469              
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
              @MultipleSelectionID,        
              1,        
              GETDATE()        
             )        
            END        
                       
         IF NOT EXISTS(SELECT 1 FROM CandidateRequirementActivityTxn WITH(NOLOCK)              
                            WHERE CandidateID=@CandidateID and RequirementID =@RequirementID and JobActivityTypeID =1)              
          BEGIN              
         Insert into CandidateRequirementActivityTxn(              
          CandidateID              
          ,RequirementID              
          ,JobActivityTypeID              
          ,JobActivityDate              
          ,CompanyID)              
          values(              
           @CandidateID,              
           @RequirementID,              
           1,              
           getdate(),              
           @CompanyID)              
          END              
              
--- Resume Upload And Update --------------------------------------------------              
              
    IF(@FileContent IS NOT NULL AND @ResumeID = 0)              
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
      CompanyID--Added by Drashti on 31st may 2017              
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
      @CompanyID--Added by Drashti on 31st may 2017                  
     );                
                  END;              
                    
                  IF NOT EXISTS ( SELECT 1 FROM CandidateResume WITH (NOLOCK) WHERE CandidateID = @CandidateID)               
                         BEGIN                                   
       INSERT INTO [dbo].CandidateResume              
        (ResumeLabel,              
        ResumeContent,              
        CreatedDate,              
        CandidateID,          
  CompanyID          
        )              
        VALUES              
        (@ResumeLabel,              
        @ResumeContent,              
        GETDATE(),              
        @CandidateID,       
  @CompanyID          
        );              
        SET @ResumeID = IDENT_CURRENT('CandidateResume');              
       END              
                    ELSE IF @ResumeContent IS NOT NULL              
      BEGIN              
                             UPDATE [dbo].CandidateResume              
                               SET              
                                   ResumeLabel = RTRIM(LTRIM(@ResumeLabel)),              
                                   ResumeContent = @ResumeContent,              
                                   CreatedDate = GETDATE(),          
           CompanyID=@CompanyID          
                             WHERE CandidateID = @CandidateID;              
                             SELECT @ResumeID = ResumeID              
                             FROM CandidateResume WITH (NOLOCK)              
                             WHERE CandidateID = @CandidateID;              
                         END              
         ELSE IF @ResumeContent IS NULL              
      BEGIN              
                             SELECT @ResumeID = ResumeID              
                             FROM CandidateResume WITH (NOLOCK)              
                             WHERE CandidateID = @CandidateID;              
      END                  
                   
      IF NOT EXISTS ( SELECT 1 FROM DisplayCandidateResume WITH (NOLOCK) WHERE CandidateID = @CandidateID)               
                         BEGIN                                         
       INSERT INTO [dbo].DisplayCandidateResume              
        (CandidateID,              
        HTMLResumeContent,              
        CompanyID)              
                             VALUES              
        (@CandidateID,              
        @ResumeContent,              
        @CompanyID              
        );              
        SET @ResumeID = IDENT_CURRENT('DisplayCandidateResume');              
       END              
                    ELSE IF @ResumeContent IS NOT NULL              
      BEGIN              
                             UPDATE [dbo].DisplayCandidateResume              
                               SET              
                                   HTMLResumeContent = @ResumeContent              
                             WHERE CandidateID = @CandidateID;              
                         END              
         ELSE IF @ResumeContent IS NULL              
      BEGIN              
                             SELECT @ResumeID = ResumeID              
                             FROM CandidateResume WITH (NOLOCK)              
             WHERE CandidateID = @CandidateID;              
      END               
                   
     END;                 
     END                      
   END              
                
  SELECT @CandidateID AS CandidateID              
    END TRY              
    BEGIN CATCH              
        EXEC uspErrorHandling;              
    END CATCH;              
    SET NOCOUNT OFF;              
END;

GO

