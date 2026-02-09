
  
CREATE PROCEDURE [dbo].[usp_IU_CandidateResumeInfo]  
/*
-- =============================================  
-- Author:  nikita  
-- Create date: 28-10-2015  
-- Description: Insert/update Candidate ResumeInfo  
--  Parameters :   
Update History:-
Srno.		UpdatedBy				UpdateOn				Comment
1.			Brijesh					27-08-2025				Added CompanyID param

*/ 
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
AS  
-- =============================================  
-- Author:  nikita  
-- Create date: 28-10-2015  
-- Description: Insert/update Candidate ResumeInfo  
--  Parameters :   
/*  
EXEC  [dbo].[usp_IU_CandidateResumeInfo]  
  @CandidateID = 864546,  
  @Prefix = NULL,  
  @FirstName = N'test',  
  @MiddleName = NULL,  
  @LastName = NULL,  
  @Birthdate = NULL,  
  @Email = NULL,  
  @VerifiedByEmail = NULL,  
  @AdditionalInfo = NULL,  
  @ProfileUpdatedOn = NULL,  
  @Password = NULL,  
  @Home = NULL,  
  @Mobile = N'3333333333',  
  @Work = NULL,  
  @Extension = NULL,  
  @Fax = NULL,  
  @CreatedOrModifiedBy = 66,  
  @CandidateMarriageStatusID = NULL,  
  @MarriageStatusTypeID = NULL,  
  @ResumeID = 844198,  
  @ResumeLabel = N'test for new phone',  
  @ResumeContent = N'"<p>test&nbsp;for new&nbsp;phone</p>"',  
  @HTMLResumeContent = N'"<p>test&nbsp;for new&nbsp;phone</p>"',  
  @CreatedDate=N'11/01/2015',  
  @DisplayCandidateResumeID = 844203,  
  @PortalID = NULL,  
  @PortalName = NULL,  
  @PortalResumeID = NULL,  
  @FlagIDs = NULL,  
  @Comment = NULL  
*/  
-- =============================================
BEGIN  
 BEGIN TRY  
  -- SET NOCOUNT ON added to prevent extra result sets from  
  SET NOCOUNT ON;  
  
  DECLARE @ID INT = 0  
  
  --send email to hr/payroll for update hired consultants mailing address / phone/ email in Sourcepros  
   EXEC usp_Consultanst_Notification_For_Update_Details   
    @CandidateID=@CandidateID  
    ,@Email=@Email  
    ,@Home=@Home  
    ,@Mobile=@Mobile  
    ,@Address1=@Address1  
    ,@ZIPCode=@ZIPCode  
    ,@ZIPCodeID=@ZIPCodeID  
  --End   
  --add/update CandidateMaster  
    
  EXEC dbo.usp_IU_CandidateMaster @CandidateID  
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
  
  SET @CandidateID = @ID  
  
  IF (@CandidateID <> 0)  
	BEGIN  
		--ADD/UPDATE/DEL CandidateMarriageStatus  
		   IF NOT EXISTS (  
			 SELECT 1  
			 FROM [CandidateMarriageStatus] WITH (NOLOCK)  
			 WHERE CandidateID = @CandidateID  
			 )  
				BEGIN  
					IF (@MARRIAGESTATUSTYPEID <> 0)  
						--INSERT  
						BEGIN  
							 INSERT INTO [DBO].[CandidateMarriageStatus] (  
							  MARRIAGESTATUSTYPEID  
							  ,CANDIDATEID  
							  )  
							 VALUES (  
							  @MARRIAGESTATUSTYPEID  
							  ,@CANDIDATEID  
							  )  
						END  
				END  
			--UPDATE  
			ELSE  
				BEGIN  
					IF (@MARRIAGESTATUSTYPEID <> 0)  
						BEGIN  
							 UPDATE [DBO].[CANDIDATEMARRIAGESTATUS]  
							 SET MARRIAGESTATUSTYPEID = @MARRIAGESTATUSTYPEID  
							 WHERE CANDIDATEID = @CANDIDATEID --and CANDIDATEMARRIAGESTATUSID=@CANDIDATEMARRIAGESTATUSID   
						END  
					ELSE  
						BEGIN  
							 DELETE [DBO].[CANDIDATEMARRIAGESTATUS]  
							 WHERE CANDIDATEID = @CANDIDATEID ---CANDIDATEMARRIAGESTATUSID=@CANDIDATEMARRIAGESTATUSID   
						END  
					--SET  @ID=@CANDIDATEMARRIAGESTATUSID  
				END  
     
		Set @ID=0  
		EXEC dbo.usp_IU_AddressMaster @Address1  
			,@Address2  
			,@ZIPCode  
			,@ZIPCodeID  
			,@AddressID  
			,@ID OUTPUT  
  
    
  
		IF( @ID<>0 and @ID is not null and NOT EXISTS (  
		 SELECT 1  
		  FROM CandidateContactTxn WITH(NOLOCK)  
		  WHERE CandidateID = @CandidateID  
		  )  
		 )  
			BEGIN  
				INSERT INTO [dbo].[CandidateContactTxn] (  
				 [AddressID]  
				 ,[CandidateID]  
				 )  
				VALUES (  
				 @ID  
				 ,@CandidateID  
				 )  
			END  
   
  
	   --------------------------START Added by Nehal T - 06/29/2017---------------------------------------  
	   --IF PSI CANDIDATE AND ZIPCODE IS NULL/BLANK THEN   
	   --GET ADDRESSID FOR THAT CANDIDATE AND DELETE IT FROM CANDIDATE CONTACT TXN AND  ADDRESS MASTER AS WELL  
	   --BECAUSE ZIP CODE IS NOT MANDATORY/EXEMPT FOR PSI CANDIDATE  
		IF @PortalNameID = 18 AND (@ZIPCODE IS NULL OR @ZIPCODE = '')  
			BEGIN           
				IF @AddressID = 0   
					BEGIN  
						SET @AddressID = (SELECT TOP 1 AddressID   
						FROM CandidateContactTxn WITH (NOLOCK)   
						WHERE CandidateID = @CandidateID) --WE DO  NOT NEED TOP 1 here but i found 1 same record in production so included top 1 in it  
					END  
  
				 DELETE FROM CandidateContactTxn   
				 WHERE CandidateID = @CandidateID AND AddressID = @AddressID  
  
				 DELETE FROM AddressMaster   
				 WHERE AddressID = @AddressID  
			END  
		----------------------------END Added by Nehal T - 06/29/2017---------------------------------------  
  
  
		IF EXISTS(select 1 from CandidateFlag with(nolock) where CandidateID=@CandidateID and FlagID in (8,11,14) --8-not rehirable , 11 - unsubscribe , 14 - DNC  
		)  
			BEGIN  
				 select @ResumeContent=ResumeContent From CandidateResume with(nolock) where CandidateID=@CandidateID   
				 select @HTMLResumeContent=HTMLResumeContent From DisplayCandidateResume with(nolock) where CandidateID=@CandidateID   
			END  
		 --add/update/del CandidateFlag  
		EXEC @ID = dbo.usp_Candidate_Flags @CandidateID  
    ,@FlagIDs  
    ,@Comment  
    ,@CreatedOrModifiedBy  
   
     
     
   --ADD/UPDATE/DEL CANDIDATEPORTAL  
   IF NOT EXISTS (  
     SELECT 1  
     FROM CandidatePortal WITH (NOLOCK)  
     WHERE CandidateID = @CandidateID  
     )  
   BEGIN  
    IF (  
      @PortalNameID <> 0  
      AND @PortalNameID IS NOT NULL  
      --Commented by Nehal  
      --AND @PORTALRESUMEID <> ''  
      --AND @PORTALRESUMEID IS NOT NULL  
      )  
     --INSERT  
    BEGIN  
     INSERT INTO [DBO].[CandidatePortal] (  
      PortalNameID  
      ,PORTALRESUMEID   
      ,CANDIDATEID  
      ,CreatedBy  
      )  
     VALUES (  
      @PortalNameID  
      ,@PORTALRESUMEID --Commented by Nehal  
      ,@CANDIDATEID  
      ,@CreatedOrModifiedBy  
      )  
    END  
   END  
     --update  
   ELSE  
   BEGIN  
    IF (  
      @PortalNameID != 0  
      AND @PortalNameID IS NOT NULL  
      --Commented by Nehal  
      --AND @PORTALRESUMEID <> ''  
      --AND @PORTALRESUMEID IS NOT NULL  
      )  
    BEGIN  
     UPDATE [DBO].[CANDIDATEPORTAL]  
     SET PortalNameID = @PortalNameID  
      ,PORTALRESUMEID = @PORTALRESUMEID --Commented by Nehal  
     WHERE CandidateID = @CandidateID  
    END  
    ELSE  
    BEGIN  
     DELETE [DBO].[CANDIDATEPORTAL]  
     WHERE CandidateID = @CandidateID  
    END  
   END  
  
   --add/update CandidateResume  
   IF NOT EXISTS (  
     SELECT 1  
     FROM CandidateResume WITH (NOLOCK)  
     WHERE CandidateID = @CandidateID  
     )  
   BEGIN  
    --insert  
    INSERT INTO [dbo].CandidateResume (  
     ResumeLabel  
     ,ResumeContent  
     ,CreatedDate  
     ,CandidateID  
     )  
    VALUES (  
     RTRIM(LTRIM(@ResumeLabel))  
     ,@ResumeContent  
     ,@CreatedDate  
     ,@CandidateID  
     )  
   END  
     --UPDATE  
   ELSE  
   BEGIN  
    UPDATE [dbo].CandidateResume  
    SET ResumeLabel = RTRIM(LTRIM(@ResumeLabel))  
     ,ResumeContent = @ResumeContent  
     ,CreatedDate = @CreatedDate  
    WHERE CandidateID = @CandidateID  
   END  
  
   --add/update dispaly CandidateResume  
   IF NOT EXISTS (  
     SELECT 1  
     FROM DisplayCandidateResume WITH (NOLOCK)  
     WHERE CandidateID = @CandidateID  
     )  
   BEGIN  
    --insert  
    INSERT INTO [dbo].DisplayCandidateResume (  
     HTMLResumeContent  
     ,CandidateID  
     )  
    VALUES (  
     @HTMLResumeContent  
     ,@CandidateID  
     )  
   END  
     --UPDATE  
   ELSE  
   BEGIN  
    UPDATE [dbo].DisplayCandidateResume  
    SET HTMLResumeContent = @HTMLResumeContent  
    WHERE CandidateID = @CandidateID  
   END  
  
    END   
  
  SELECT @CandidateID  
 END TRY  
  
 BEGIN CATCH  
  EXEC dbo.uspErrorHandling  
 END CATCH;  
END

GO

