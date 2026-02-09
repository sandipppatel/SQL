CREATE PROCEDURE [Beta_usp_U_Candidate_FromReview]  
-- =============================================  
-- Author : Haresh Kyada  
-- Create date : 11/26/2018  
-- Description : Insert/update Candidate ResumeInfo  
-- =============================================  
 -- Add the parameters for the stored procedure here    
 @CandidateID INT = 0  
 --Source/Portal Information  
 ,@PortalNameID INT=NULL  
 ,@IsVeterans BIT=NULL  
 --Personal Information  
 ,@Prefix VARCHAR(10) = NULL  
 ,@FirstName VARCHAR(50) = NULL  
 ,@MiddleName VARCHAR(30) = NULL  
 ,@LastName VARCHAR(50) = NULL  
 ,@Email VARCHAR(255) = NULL  
 --CandidatePhone  
 ,@Mobile VARCHAR(15) = NULL  
 ,@Home VARCHAR(15) = NULL  
 ,@Work VARCHAR(15) = NULL  
 ,@WorkExt VARCHAR(10) = NULL   
 ,@SSN VARCHAR(250) = NULL  
 ,@Birthdate DATETIME = NULL  
 ,@VisaID INT = 0  
 ,@VisaExpiryDate DATETIME = NULL  
 ,@VisaNote VARCHAR(500) = NULL  
 --Contact Information & Notes  
 ,@Address1 VARCHAR(200) = NULL  
 ,@Address2 VARCHAR(200) = NULL  
 ,@ZIPCode VARCHAR(20) = NULL  
 ,@ZIPCodeID INT= NULL  
 ,@AddressID INT = 0  
 ,@AdditionalInfo VARCHAR(MAX)=NULL  
 ,@Cities VARCHAR(MAX) = NULL  
 ,@States VARCHAR(MAX) = NULL  
 ,@CreatedOrModifiedBy INT = 0  
 ,@SelectionID INT=0  
 ,@CompanyID TINYINT=NULL   
 ,@DisabilityID INT = 0  
 ,@VeteranServeID INT = 0  
 ,@EthnicityID INT = 0  
 ,@HumanRaceID INT = 0  
 ,@GenderID INT = 0  
 ,@SubmittedResumes CandidateSubmittedResumeType READONLY   
AS  
BEGIN  
 BEGIN TRY  
  -- SET NOCOUNT ON added to prevent extra result sets from  
  SET NOCOUNT ON;  
  
  DECLARE @ID INT = 0  
  
  --add/update CandidateMaster  
  IF (EXISTS(Select 1 from vw_HiredCandidateList Vw WITH(NOLOCK) WHERE VW.CandidateID = @CandidateID))  
   BEGIN  
    INSERT INTO HiredCandidateLog(CandidateID,Birthdate,Address1,Address2,Zipcode,VisaID,VisaNote,VisaExpiryDate  
      ,FromTab,CreatedBy,CreatedDate)  
     Values(@CandidateID  
     ,convert(varchar(20),@Birthdate),@Address1,@Address2,@ZIPCode  
     ,@VisaID,@VisaNote,@VisaExpiryDate,'From Submisison Review',@CreatedOrModifiedBy,GETDATE())  
    END  
  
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
		        @EntryStage = 'Submission Details', 
		        @CreatedBy = @CreatedOrModifiedBy,
				@SelectionID = @SelectionID;  
		END


  UPDATE [dbo].[CandidateMaster]  
    SET Prefix = RTRIM(LTRIM(@Prefix))  
     ,FirstName = RTRIM(LTRIM(@FirstName))  
     ,MiddleName = RTRIM(LTRIM(@MiddleName))  
     ,LastName = RTRIM(LTRIM(@LastName))  
     ,SSN = RTRIM(LTRIM(@SSN))  
     ,Birthdate = @Birthdate  
     ,Email = RTRIM(LTRIM(LOWER(@Email)))  
     ,AdditionalInfo=@AdditionalInfo  
     ,ProfileUpdatedOn = GETDATE()  
     ,Home = @Home  
     ,Mobile = @Mobile  
     ,WORK = @Work  
     ,WorkExt = @WorkExt  
     ,ModifiedBy = @CreatedOrModifiedBy  
     ,ModifiedDate = GETDATE()  
     ,CompanyID=@CompanyID  
    WHERE CandidateID = @CandidateID  
     AND CompanyID=@CompanyID  
      
    
  IF (@CandidateID <> 0)  
   BEGIN  
    --update Veterans flag  
     IF(@IsVeterans=1)  
      BEGIN  
       IF NOT EXISTS(SELECT 1 FROM CandidateFlag WITH(NOLOCK) WHERE   
        CandidateID=@CandidateID AND FlagID=19 AND CompanyID=@CompanyID)  
        BEGIN  
         INSERT INTO CandidateFlag(CandidateID,FlagID,Comment,UserId,CreatedDate,CompanyID)  
         SELECT @CandidateID,19,'',@CreatedOrModifiedBy,GETDATE(),@CompanyID  
        END  
      END  
     ELSE  
      BEGIN  
       DELETE FROM CandidateFlag WHERE CandidateID=@CandidateID AND FlagID=19   
        AND CompanyID=@CompanyID  
      END  
       
  
    --end of update flag  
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
           SET Address1 = RTRIM(LTRIM(@Address1))   
            ,Address2 = RTRIM(LTRIM(@Address2))   
            ,ZIPCodeID = @ZIPCodeID  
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
       
    --ADD/UPDATE/DEL CANDIDATEPORTAL  
    IF (@PortalNameID <> 0 AND @PortalNameID IS NOT NULL)  
      --INSERT  
     BEGIN  
      IF NOT EXISTS (SELECT 1 FROM CandidatePortal WITH (NOLOCK)  
        WHERE CandidateID = @CandidateID)  
       BEGIN  
        INSERT INTO [DBO].[CandidatePortal] (  
         PortalNameID  
         ,PortalResumeID   
         ,CandidateID  
         ,CreatedBy  
         ,CompanyID  
         )  
        VALUES (  
         @PortalNameID  
         ,NULL  
         ,@CandidateID  
         ,@CreatedOrModifiedBy  
         ,@CompanyID  
         )  
       END  
      --update  
      ELSE  
       BEGIN  
        UPDATE [DBO].[CandidatePortal]  
         SET PortalNameID = @PortalNameID            
          ,CompanyID=@CompanyID  
         WHERE CandidateID = @CandidateID  
       END        
     END  
    ELSE  
     BEGIN  
      DELETE [DBO].[CandidatePortal]  
       WHERE CandidateID = @CandidateID  
     END  
  
    EXEC [dbo].[Beta_usp_IU_CandidateVisa]   
     @VisaID  
    ,@VisaExpiryDate  
    ,@VisaNote  
    ,@CandidateID  
    ,@CompanyID  
         
    --submitted Resume  
    IF (SELECT COUNT(0) FROM @SubmittedResumes)>0  
     BEGIN  
      INSERT INTO [dbo].[SubmissionResume]  
       ([CandidateID]  
       ,[FileName]  
       ,[FileExtension]  
       ,[FileType]  
       ,[FileContent]  
       ,[CreatedBy]  
       ,[CreatedDate]  
       ,[ModifiedBy]  
       ,[ModifiedDate]  
       ,[CompanyID])  
      SELECT   
       @CandidateID  
       ,a.FileName  
       ,a.FileExtension  
       ,a.FileType  
       ,a.FileContent  
       ,@CreatedOrModifiedBy  
       ,GETDATE()  
       ,@CreatedOrModifiedBy  
       ,GETDATE()  
       ,@CompanyID   
      FROM @SubmittedResumes a  
      WHERE (a.ResumeID = 0 OR a.ResumeID IS NULL) AND a.FileContent IS NOT NULL  
      
      UPDATE [dbo].SubmissionResume  
       SET [FileName] = a.FileName  
        ,FileExtension = a.FileExtension  
        ,FileType  = a.FileType  
        ,FileContent = a.FileContent  
        ,ModifiedBy=@CreatedOrModifiedBy  
        ,ModifiedDate=GETDATE()  
      FROM @SubmittedResumes a  
       WHERE a.ResumeID <> 0  AND a.ResumeID IS NOT NULL  
        AND a.ResumeID = SubmissionResume.ResumeID  
        AND a.FileContent IS NOT NULL  
     END  
    --releocation   
    --add/update CandidateRelocation  
    DECLARE @Relocation BIT =0  
    IF @Cities IS NOT NULL OR @Cities<>'' OR @States IS NOT NULL OR @States<>''  
     BEGIN  
      SET @Relocation=1  
     END  
  
    Exec [dbo].[Beta_usp_IU_Candidate_Relocation]  
     @CandidateID   
     ,@Cities   
     ,@States  
     ,0  
     ,@Relocation  
     ,@CompanyID   
     
    --===update submisison resume latest for submission   
    DECLARE @SubmissionID INT  
    DECLARE @ResumeID INT  
    SELECT @SubmissionID=SM.SubmissionID FROM SubmissionMaster SM   
     INNER JOIN SubmissionTXN STXN WITH(NOLOCK)  
      ON SM.SubmissionID=STXN.SubmissionID  
     INNER JOIN MultipleSelection MS WITH(NOLOCK)  
      ON STXN.MultipleSelectionID=MS.MultipleSelectionID  
     WHERE MS.SelectionID=@SelectionID  
    IF @SubmissionID>0  
     BEGIN  
      SELECT TOP 1 @ResumeID=ResumeID FROM SubmissionResume  
      WHERE CandidateID=@CANDIDATEID   
      ORDER BY ModifiedDate DESC  
  
      UPDATE SubmissionMaster SET ResumeID=@ResumeID WHERE SubmissionID=@SubmissionID  
     END  
   
    --Added Code  By shailesh Desai for Insert Candidate Details On 19 May 2023  
	IF  EXISTS(SELECT 1 FROM GenderMaster WHERE GenderID=@GenderID) 
	BEGIN
    IF NOT EXISTS(SELECT 1 FROM CandidateGenderTxn WHERE CandidateID=@CandidateID)  
     BEGIN  
         INSERT INTO CandidateGenderTxn(  
          CandidateID,  
       GenderID)  
          VALUES(  
          @CandidateID,  
          @GenderID)  
     END  
     ELSE  
     BEGIN  
         UPDATE CandidateGenderTxn   
            SET   
                GenderID =@GenderID  
            where CandidateID=@CandidateID  
        END  
		END
   IF  EXISTS(SELECT 1 FROM EthnicityMaster WHERE EthnicityID=@EthnicityID)  
   BEGIN
      IF NOT EXISTS(SELECT 1 FROM CandidateEthnicityTxn WHERE CandidateID=@CandidateID)  
      BEGIN  
       INSERT INTO CandidateEthnicityTxn(  
        CandidateID,  
        EthnicityID)  
        VALUES(  
        @CandidateID,  
        @EthnicityID)  
      END  
      ELSE  
      BEGIN  
       UPDATE CandidateEthnicityTxn   
       SET   
        EthnicityID =@EthnicityID  
       where CandidateID=@CandidateID  
      END  
	  END

   
     IF EXISTS(SELECT 1 FROM HumanRaceMaster WHERE HumanRaceID=@HumanRaceID)  
     BEGIN  
      IF NOT EXISTS(SELECT 1 FROM CandidateRaceTxn WHERE CandidateID=@CandidateID)  
      BEGIN  
       INSERT INTO CandidateRaceTxn(  
        CandidateID,  
        HumanRaceID)  
        VALUES(  
        @CandidateID,  
        @HumanRaceID)  
      END  
      ELSE  
      BEGIN  
       UPDATE CandidateRaceTxn   
       SET   
        HumanRaceID =@HumanRaceID  
       where CandidateID=@CandidateID  
      END  
     END  
     IF EXISTS(SELECT 1 FROM DisabilityMaster WHERE DisabilityID=@DisabilityID)  
     BEGIN  
      IF NOT EXISTS(SELECT 1 FROM CandidateDisabilityTxn WHERE CandidateID=@CandidateID)  
      BEGIN  
       INSERT INTO CandidateDisabilityTxn(  
        CandidateID,  
        DisabilityID)  
        VALUES(  
        @CandidateID,  
        @DisabilityID)  
      END  
      ELSE  
      BEGIN  
       UPDATE CandidateDisabilityTxn   
       SET   
        DisabilityID =@DisabilityID  
       where CandidateID=@CandidateID  
      END  
    END  
    IF EXISTS(SELECT 1 FROM VeteranServeMaster WHERE VeteranServeID=@VeteranServeID)  
    BEGIN  
      IF NOT EXISTS(SELECT 1 FROM CandidateVeteranServeTxn WHERE CandidateID=@CandidateID)  
      BEGIN  
       INSERT INTO CandidateVeteranServeTxn(  
        CandidateID,  
        VeteranServeID)  
        VALUES(  
        @CandidateID,  
        @VeteranServeID)  
      END  
      ELSE  
      BEGIN  
       UPDATE CandidateVeteranServeTxn   
       SET   
        VeteranServeID =@VeteranServeID  
       where CandidateID=@CandidateID  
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

