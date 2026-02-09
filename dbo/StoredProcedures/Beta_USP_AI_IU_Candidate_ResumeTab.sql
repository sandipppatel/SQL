CREATE PROCEDURE [dbo].[Beta_USP_AI_IU_Candidate_ResumeTab]      
-- =============================================      
--  Author : Haresh Kyada      
-- Create date : 21-10-2017      
-- Description : Insert/update Candidate ResumeInfo      
-- =============================================      
/*      
--Change History      
--Sr,No         Name                   Date              CAB ID/Reason                                                              Changes       
 1.       Anugrah Shrivastava    7 Sept 2023         For some tables CompanyID cannot be null. SP was missing this param    Added @CompanyID param       
 2.       Anugrah Shrivastava    28 Nov 2023           Improve Speed                 Removed unused SPs      
 3.       Anugrah Shrivastava    5 Feb 2024           Addition Email not getting inserted BugID: 1930       Added AdditionalEmail Parameter      
 4.       Kushal K.P             26 Nov 2025         HireNYC Flag Logic  
*/      
 -- Add the parameters for the stored procedure here        
--DECLARE      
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
 --CandidatePhone      
 ,@Home VARCHAR(15) = NULL      
 ,@Mobile VARCHAR(15) = NULL      
 ,@Work VARCHAR(15) = NULL      
 ,@Extension VARCHAR(10) = NULL      
 ,@Fax VARCHAR(15) = NULL      
 ,@OtherPhone VARCHAR(15) = NULL      
 ,@CreatedOrModifiedBy INT = 0      
 --CandidateMarriageStatus      
 -- ,@CandidateMarriageStatusID int=0      
 ,@MarriageStatusTypeID INT = 0      
 --CandidateResume      
 --,@ResumeID int=0      
 ,@ResumeLabel VARCHAR(100) = NULL      
 ,@HTMLResumeContent VARCHAR(max) = NULL      
 ,@ResumeContent VARCHAR(max) = NULL      
 ,@CreatedDate DATETIME = NULL      
 --DisplayCandidateResume      
 -- ,@DisplayCandidateResumeID int=0      
 --CandidatePortal      
 -- ,@PortalID int=0      
 ,@PortalNameID INT=NULL      
 ,@PortalResumeID VARCHAR(50) = NULL      
 --CandidateFlag      
 ,@FlagIDs VARCHAR(max) = NULL      
 ,@Comment VARCHAR(MAX) = NULL      
       
 --CandidateAdress      
 ,@Address1 VARCHAR(200) = NULL      
 ,@Address2 VARCHAR(200) = NULL      
 ,@ZIPCode NVARCHAR(15) = NULL      
 ,@ZIPCodeID INT = 0      
 ,@AddressID INT = 0      
 ,@IsRAR BIT = 0      
 ,@CountryID INT = 1      
 ,@CompanyID INT = 1      
 ,@AdditionalEmails  VARCHAR(1300) = NULL      
 AS      
BEGIN      
 BEGIN TRY      
  -- SET NOCOUNT ON added to prevent extra result sets from      
  SET NOCOUNT ON;   
    
 IF  EXISTS (SELECT 1 FROM UserMaster WIth (NOLOCK)WHERE UserID =@CreatedOrModifiedBy)  
 BEGIN   
  SET @CreatedOrModifiedBy=@CreatedOrModifiedBy  
 END  
 ELSE   
   BEGIN   
   SET @CreatedOrModifiedBy=55  
   END  
  DECLARE @ID INT = 0      
       
  --add/update CandidateMaster      
  EXEC dbo.Beta_USP_AI_IU_CandidateMaster       
   @CandidateID      
   ,@Prefix      
   ,@FirstName      
   ,@MiddleName      
   ,@LastName      
   ,@SSN      
   ,@Birthdate      
   ,@Email       
   ,NULL        
   ,@VerifiedByEmail      
   ,@AdditionalInfo         
   ,@ProfileUpdatedOn      
   ,@Password      
   ,@Home      
   ,@Mobile      
   ,@Work      
   ,@Extension      
   ,@Fax      
   ,@OtherPhone       
   ,@CreatedOrModifiedBy      
   ,@IsRAR      
   ,@CountryID      
   ,@CompanyID      
   ,@ID OUTPUT      
   select @ID      
      
  SET @CandidateID = @ID      
      
      
       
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
      
--IF  (@Email IS NOT NULL or @Email <>'')       
--BEGIN      
--IF NOT EXISTS (SELECT 1 From CandidateMaster WITH (NOLOCK) WHERE CandidateID=@CandidateID AND Email =@Email)      
--BEGIN      
--If NOT Exists (SELECT 1 From CandidateAdditionalEmail WITH (NOLOCK) WHERE CandidateID=@CandidateID AND AdditionalEmail =@Email)      
--BEGIN      
      
--     INSERT INTO CandidateAdditionalEmail(CandidateID,AdditionalEmail)      
--               VALUES( @CandidateID,@Email)      
--END       
--END      
--END      
      
      
  IF (@CandidateID <> 0)      
   BEGIN      
    --Candidate Notes      
    IF (@AdditionalInfo IS NOT NULL OR @AdditionalInfo<>'')      
     BEGIN      
      IF NOT EXISTS (SELECT 1 FROM [CandidateNotes] WITH (NOLOCK) WHERE CandidateID = @CandidateID)      
       BEGIN      
       --INSERT          
        INSERT INTO [DBO].[CandidateNotes] (CandidateID,Notes,CompanyID)      
        VALUES (@CandidateID,@AdditionalInfo,@CompanyID)               
       END      
      --UPDATE      
      ELSE      
       BEGIN      
        UPDATE [DBO].CandidateNotes      
         SET Notes = @AdditionalInfo               
        WHERE CandidateID = @CandidateID      
       END      
     END      
    ELSE      
     BEGIN      
      DELETE [DBO].[CandidateNotes]      
       WHERE CandidateID = @CandidateID      
     END      
      
      
      
      
      
    --insert/update CandidateAdditionalEmail      
    ----DECLARE @tblEmail TABLE(rowId INT,Email varchar(255))      
    ------INSERT INTO @tblEmail      
    ------SELECT * FROM Split(@AdditionalEmails, ',')       
         
    ----   DELETE FROM CandidateAdditionalEmail      
    ----WHERE CandidateID= @CandidateID      
    ---- AND AdditionalEmail NOT IN (SELECT Email FROM @tblEmail)      
          
    ----DELETE FROM @tblEmail      
    ----WHERE Email in(SELECT AdditionalEmail FROM CandidateAdditionalEmail      
    ---- WHERE CandidateID=@CandidateID)      
      
    ----   INSERT INTO CandidateAdditionalEmail(CandidateID,AdditionalEmail,CompanyID)      
    ----            SELECT @CandidateID,Email,@CompanyID      
    ---- FROM @tblEmail      
    ------End of insert/update CandidateAdditionalEmail      
      
          
          
    --Address Master      
    SET @ID=0         
      
    SELECT @AddressID=AddressID       
     FROM CandidateContactTxn WITH(NOLOCK)      
      WHERE CandidateID = @CandidateID      
    IF @PortalNameID<>18 -- PSI PORTAL ID       
     BEGIN            
      IF(@ZIPCodeID = 0)      
       BEGIN        
        SELECT TOP 1 @ZIPCodeID = ZIPCodeID FROM ZIPCodeMaster WITH (NOLOCK)       
        WHERE  ZIPCode = RTRIM(LTRIM(@ZIPCode))         
       END      
                 
      IF(@ZIPCodeID > 0)       
       BEGIN        
        IF NOT EXISTS (SELECT 1 FROM CandidateContactTxn WITH (NOLOCK)       
         WHERE CandidateID = @CandidateID)      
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
           SET Address1 = ISNULL( RTRIM(LTRIM(@Address1)),Address1  )      
         ,Address2 = ISNULL(RTRIM(LTRIM(@Address2)),Address2 )      
            ,ZIPCodeID = ISNULL(@ZIPCodeID,ZIPCodeID )      
            ,CompanyID=@CompanyID      
           WHERE  AddressID = @AddressID       
         END      
       END      
      ELSE      
       BEGIN      
        DELETE FROM CandidateContactTxn WHERE CandidateID =@CandidateID      
        DELETE FROM AddressMaster WHERE AddressID = @AddressID      
       END      
          
     END      
    ELSE      
     BEGIN      
      DELETE FROM CandidateContactTxn       
       WHERE CandidateID = @CandidateID AND AddressID = @AddressID      
      DELETE FROM AddressMaster       
       WHERE AddressID = @AddressID      
     END      
          
    --add/update CandidateResume      
    IF  EXISTS (SELECT 1 FROM CandidateResume WITH (NOLOCK)WHERE CandidateID = @CandidateID)           
     BEGIN      
      UPDATE [dbo].CandidateResume      
 SET ResumeLabel = RTRIM(LTRIM(@ResumeLabel))      
       ,ResumeContent = @ResumeContent      
       ,CreatedDate = NULL      
       ,CompanyID=@CompanyID      
      WHERE CandidateID = @CandidateID      
     END      
     ELSE      
     BEGIN      
      --insert      
      INSERT INTO [dbo].CandidateResume (      
       ResumeLabel      
       ,ResumeContent      
       ,CreatedDate      
       ,CandidateID      
       ,CompanyID      
       )      
      VALUES (      
       RTRIM(LTRIM(@ResumeLabel))      
       ,@ResumeContent      
       ,GETDATE()      
       ,@CandidateID         ,@CompanyID      
       )      
     END      
          
           
      
    -- --add/update dispaly CandidateResume      
    IF NOT EXISTS ( SELECT 1 FROM DisplayCandidateResume WITH (NOLOCK)      
       WHERE CandidateID = @CandidateID      
      )      
     BEGIN      
      --insert      
      INSERT INTO [dbo].DisplayCandidateResume (      
       HTMLResumeContent      
       ,CandidateID      
       ,CompanyID      
       )      
      VALUES (      
       @HTMLResumeContent      
       ,@CandidateID      
       ,@CompanyID      
       )      
     END      
      --UPDATE      
    ELSE      
     BEGIN      
      UPDATE [dbo].DisplayCandidateResume      
       SET HTMLResumeContent = @HTMLResumeContent      
       ,CompanyID=@CompanyID      
      WHERE CandidateID = @CandidateID      
     END      
      
          
    --Additional Emails      
    IF @AdditionalEmails IS NOT NULL OR @AdditionalEmails <>''      
    BEGIN      
    EXEC [usp_IU_CandidateAdditionalEmail] @CandidateID = @CandidateID, @Emails = @AdditionalEmails      
    END      
    --ADD/UPDATE/DEL CANDIDATEPORTAL      
   IF (@PortalNameID <> 0 OR @PortalNameID IS NOT NULL)      
    -- INSERT      
    BEGIN      
  DECLARE @PortalName VARCHAR (50)=NULL      
    IF @PortalNameID=10 AND @CreatedOrModifiedBy =2602      
     BEGIN      
         SET @PortalName='ResumeBuilder'      
       END       
    ELSE       
     BEGIN       
         Select Top 1 @PortalName=PortalNameText FROM PortalNameMaster WITH (NOLOCK)WHERE PortalNameID = @PortalNameID      
     END      
             
        IF EXISTS (SELECT 1 FROM CandidatePortal WITH (NOLOCK)WHERE CandidateID = @CandidateID)      
        BEGIN      
            UPDATE [DBO].[CandidatePortal]      
                SET PortalNameID = @PortalNameID      
                    ,PortalResumeID = @PortalResumeID       
                    ,CompanyID = @CompanyID      
                WHERE CandidateID = @CandidateID      
        END      
  ELSE      
    BEGIN      
            INSERT INTO [DBO].[CandidatePortal] (      
                 PortalName      
                ,PortalNameID      
                ,PortalResumeID       
                ,CandidateID      
                ,CreatedBy      
                ,CreatedDate      
                ,CompanyID      
                ,DateOfReferral      
                ,ProfileUrl      
                ,WorkSpaceID      
                ,LinkID      
            )      
            VALUES (      
                @PortalName      
                ,@PortalNameID      
                ,@PortalResumeID      
                ,@CandidateID      
                ,@CreatedOrModifiedBy      
                ,GETDATE()      
                ,@CompanyID      
                ,NULL      
                ,NULL      
                ,NULL      
                ,NULL      
            )      
        END      
        -- UPDATE      
              
    END      
ELSE      
    BEGIN      
        DELETE FROM [DBO].[CandidatePortal]      
            WHERE CandidateID = @CandidateID      
    END   

            -- portal text
        DECLARE @PortalNameText VARCHAR(200) =
        (
            SELECT PortalNameText 
            FROM portalnamemaster WITH (NOLOCK)
            WHERE PortalNameID = @PortalNameID
        );

        -- HireNYC flag id
        DECLARE @FlagID INT =
        (
            SELECT FlagID 
            FROM FlagMaster WITH (NOLOCK)
            WHERE FlagName = 'HireNYC'
        );

        -- Insert HireNYC flag if required
        IF @PortalNameText = 'HireNYC'
        BEGIN
            IF NOT EXISTS 
            (
                SELECT 1 
                FROM CandidateFlag WITH (NOLOCK)
                WHERE FlagID = @FlagID
                AND CandidateID = @CandidateID
                AND CompanyID = @CompanyID
            )
            BEGIN
                INSERT INTO CandidateFlag 
                (
                    CandidateID,
                    FlagID,
                    Comment,
                    CompanyID,
                    UserID
                )
                VALUES 
                (
                    @CandidateID,
                    @FlagID,
                    @Comment,
                    @CompanyID,
                    @CreatedOrModifiedBy
                );
            END
        END

 



      
   END      
        
  SELECT @CandidateID      
 END TRY      
      
 BEGIN CATCH      
  EXEC dbo.uspErrorHandling      
 END CATCH;      
END

GO

