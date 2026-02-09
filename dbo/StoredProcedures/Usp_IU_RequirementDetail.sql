



CREATE PROCEDURE [Usp_IU_RequirementDetail]
-- =============================================
-- Author:		Sandip Patel.
-- Create date: 04-11-2015
-- Description: Insert RequirementDetail 
-- Parameters	:	Exec [Usp_IU_RequirementDetail] 
--			paratemers will pass later
-- =============================================
/*
---=======================================
Update By	:	Sandip Patel
Update Date	: 14 Jun 2018
Desc		: Execute Statement writen for new created table. New Table name is RequirementClientCategory.
*/
-- Add the parameters for the stored procedure here		
	@RequirementID INT =0
	,@RequirementCode	VARCHAR(150) = null
	,@ClientJobCode	VARCHAR(100) = null
	,@JobTitleID	INT	=0
	,@JobTypeID	INT	=0
	,@ClientID	INT	=0
	,@CategoryID	INT	=0
	,@PositionsOpened	INT	=0
	,@Slots	INT	=0
	,@RequirementOpenDate	DATETIME =null
	,@RequirementCloseTentativeDate	DATETIME	=null
	,@RequirementDuration	VARCHAR(120) =null
	,@RequirementJobDescription	VARCHAR(max) =null
	,@ActualRequirement	VARCHAR(max) =null
	,@IsClientUpdated	BIT	 =null
	,@IsDeleted	BIT	=null
	,@IsRequirementOpenDateASAP	BIT	=null
	,@CreatedOrModifiedBy INT=0 
	,@DueDate DATETIME =null
		
	,@Address1 VARCHAR(200)=NULL
	,@Address2  VARCHAR(200)=NULL	
	,@ZIPCode NVARCHAR(15)=NULL
	,@ZIPCodeID INT = 0
	,@AddressID INT = 0

	,@RequirementMarketingNoteText	VARCHAR(max) = null
	 
	,@MandatorySkill1	VARCHAR(500) =null
	,@MandatorySkill2	VARCHAR(500)=null
	,@MandatorySkill3	VARCHAR(500)=null
	,@MandatorySkill4	VARCHAR(500)=null
	  
	,@StatusID INT =0
	  
	,@VisaID INT =0
	  
	,@RequirementShiftTimingFrom	VARCHAR(8) = null
	,@RequirementShiftTimingTo	VARCHAR(8) =null
	,@RequirementHoursPerWeek	NUMERIC(8,2)=0
	
	,@InterviewStartDate	datetime =null
	,@InterviewEndDate	datetime  =null
	  
	,@BillRateFromClient	NUMERIC(9,2) = 0
	,@PayRateToCandidate	NUMERIC(9,2) =0
	,@PayRateTypeID		INT	=0
	  
	,@RequirementUpdateClientText	VARCHAR(max) =null
	  
	,@ClientContactTxnIDs VARCHAR(500) = null

	,@RequirementManager INT = null
	,@TeamLead INT =null
	,@ResourceCoordinator INT  =null
	,@AccountManager INT =null
	,@IsTLApproved BIT =0
	,@IsRCApproved BIT =0
	
	,@ContractTypeIDs VARCHAR(MAX) = null	
	,@HiringManagerIDs   VARCHAR(MAX) = null	
	,@SubClientIDs   VARCHAR(MAX) = null
	,@SubjectLine	VARCHAR(255)=NULL
	,@IsRAR BIT = 0 
	,@IsVetsRequirement BIT = 0
	,@BDMUserID int=0
	,@FLSAClassificationID int = 0
	,@OverWriteKeywords VARCHAR(MAX)=NULL -- 20-04-2018 Haresh --overwrite restrict keywords on job desc	
	,@RequirementClientCategory varchar(500) = null
	,@IsUnescortedNuclearAccess BIT=NULL
	,@IsExportControlRequirement BIT=NULL
	,@IsHeroBridgeRequirement BIT=NULL

AS
BEGIN
	BEGIN TRY
	-- SET NOCOUNT ON added to prevent extra result sets from
	
	SET NOCOUNT ON;
	DECLARE @ID INT=0, @ReqID INT = 0 
	
	--Add/Update RequirementMaster
	Exec @ReqID = Usp_IU_RequirementMaster  @RequirementID 
		,@RequirementCode
		,@ClientJobCode
		,@JobTitleID 
		,@JobTypeID	
		,@ClientID	
		,@CategoryID	
		,@PositionsOpened	
		,@Slots	
		,@RequirementOpenDate	
		,@RequirementCloseTentativeDate	
		,@RequirementDuration	
		,@RequirementJobDescription	
		,@ActualRequirement	
		,@IsClientUpdated	
		,@IsDeleted	
		,@IsRequirementOpenDateASAP
		,@CreatedOrModifiedBy
		,@SubjectLine
		,@DueDate
		,@IsRAR
		,@IsVetsRequirement
		,@FLSAClassificationID
		,@IsUnescortedNuclearAccess
		,@IsExportControlRequirement
		,@IsHeroBridgeRequirement
		
	if (@ReqID is not null and @ReqID <> 0 )
	BEGIN
	
	DECLARE @NewRequirement int=0
	IF (@RequirementID is null or @RequirementID = 0)
	BEGIN
		SET @RequirementID  = @ReqID
		SET @NewRequirement=@ReqID
	END
	
	--overwrite keywords log
	IF(@OverWriteKeywords IS NOT NULL OR @OverWriteKeywords<>'')
		BEGIN
			INSERT INTO RequirementJobDescOverWriteKeywords(RequirementID,OverWriteKeyword,UserID,AllowedDate,TextType)
			VALUES(@RequirementID,@OverWriteKeywords,@CreatedOrModifiedBy,GETDATE(),1)
		END
	--end of log
	
	SELECT @RequirementID
	
	--Requirement business  Development Manager
	EXEC dbo.Usp_IU_RequirementBusinessDevelopmentManagerUserTxn @RequirementID,@BDMUserID
							
	--add/update RequirementLocation for new address
	 EXEC dbo.USP_IU_RequirementLocation  @AddressID, @Address1, @Address2,@ZIPCode, @ZIPCodeID, @RequirementID
	 
	--add/update RequirementMarketingNote 
	--30-04-2018 -- for marketing note for restrict keywords
	--comment by : Haresh Kyada
	--EXEC Usp_IU_RequirementMarketingNote @RequirementMarketingNoteText, @RequirementID
	
	--add/update RequirementSkill  
	 EXEC Usp_IU_RequirementSkill	@MandatorySkill1
									 ,@MandatorySkill2
									 ,@MandatorySkill3
									 ,@MandatorySkill4
									 ,@RequirementID		
				 
				 
	----add/update RequirementStatusTxn 		 
	 EXEC Usp_IU_RequirementStatusTxn @StatusID
									, @RequirementID			 
				 
				 
	----add/update RequirementVisa 			 
	 EXEC Usp_IU_RequirementVisa	@VisaID		
									, @RequirementID	  
 
 --	--add/update RequirementShiftTimings 			 
	 EXEC Usp_IU_RequirementShiftTimings	@RequirementShiftTimingFrom
											,@RequirementShiftTimingTo	
											,@RequirementHoursPerWeek
											,@RequirementID	 
 
 --	--add/update RequirementInterviewDates 			 
     EXEC Usp_IU_RequirementInterviewDates  @InterviewStartDate
											,@InterviewEndDate
											,@RequirementID	     
	
	----add/update RequirementRate
	EXEC Usp_IU_RequirementRate	@BillRateFromClient											
								,@PayRateToCandidate	
								,@PayRateTypeID		
								,@RequirementID	   
								
	----add/update RequirementUpdateClient
	--30-04-2018 --move client update and marketing note in seperate sp for marketing note for restrict keyeord
	--comment by : Haresh Kyada
	--EXEC Usp_IU_RequirementUpdateClient @RequirementUpdateClientText, @RequirementID
								
	----add/update Usp_IU_RequirementVMSManager
	EXEC Usp_IU_RequirementVMSManager @RequirementID, @ClientContactTxnIDs
			
	----add/update Usp_IU_RequirementUserTxn
	
	EXEC Usp_IU_RequirementUserTxn @RequirementID, @RequirementManager, @TeamLead, @ResourceCoordinator, @AccountManager,@IsTLApproved, @IsRCApproved		 
		
	----add/update usp_Requirement_ContractTypes
	IF @JobTypeID = 1 
		BEGIN
			Exec usp_Requirement_ContractTypes  @RequirementID, @ContractTypeIDs 
		END	
	Else
		BEGIN
			DELETE FROM RequirementContractTypeTxn WHERE RequirementID = @RequirementID
		END	
	----add/update usp_Requirement_HiringManager
	EXEC usp_Requirement_HiringManager  @RequirementID, @HiringManagerIDs 
	
	----add/update usp_Requirement_SubClient

	EXEC usp_Requirement_SubClient  @RequirementID, @SubClientIDs 

	---- Insert Requirement Points............
	EXEC Usp_RequirementPointCalc @RequirementID
	
	EXEC [dbo].[Usp_IU_RequirementCategoryDetail] 
				    @RequirementClientCategory,
				    @RequirementID,
				    @CreatedOrModifiedBy

	--NEW requirement Enter then email Alerts to AM
	IF (@NewRequirement<>0)
		BEGIN

			----------NEW requirement Enter then send push notification to Candidate
			--------EXEC [dbo].[Usp_RTN_IU_CloudNotificationForRecommendation] @NewRequirement, @Zipcode

			DECLARE @Email varchar(255)=NULL
			Declare @EmailBody varchar(max)
			
			select @EmailBody=EmailAlertText from emailalertsTemplate where EmailAlertType=1
			SELECT 
			@EmailBody=replace(@EmailBody,'#RequirementID#',RM.RequirementID),
			@EmailBody=replace(@EmailBody,'#RequirementCode#',RM.RequirementCode),
			@EmailBody=replace(@EmailBody,'#ClientName#',CM.ClientName),
			@EmailBody=replace(@EmailBody,'#JobTitleText#',JTM.JobTitleText),
			@EmailBody=replace(@EmailBody,'#JobLocation#',AD.CityName+ ','+AD.StateShortName+','+AD.ZIPCode),
			@EmailBody=replace(@EmailBody,'#AccountManager#',AM.DisplayUserName),
			@EmailBody=replace(@EmailBody,'#TeamLead#',isnull(TL.DisplayUserName,''))
			,@Email=fm.email	
			FROM RequirementMaster RM with(nolock) 
					inner  join ClientMaster CM with(nolock) 
						on cm.ClientID=rm.ClientID
					inner join JobTitleMaster JTM with(nolock) 
						on jtm.JobTitleID=RM.JobTitleID
					inner join RequirementLocation RL with(nolock) 
						on rl.RequirementID=RM.RequirementID
					inner join vw_AddressDetail AD with(nolock) 
						on ad.AddressID=RL.AddressID
					left join RequirementUserTxn RUT with(nolock) 
						on RUT.RequirementID=RM.RequirementID
					inner join UserMaster AM with(nolock) 
						on AM.UserID=RUT.AccountManager
					left join UserMaster TL with(nolock) 
						on TL.UserID=RUT.TeamLead
					inner join UserAlerts UA with(nolock) 
						on ua.StateID=ad.StateID
					left join UserCompanyTxn UCT with(nolock) 
						on uct.UserID=UA.UserID and uct.ClientAccountTypeID=1
					left join FromEmailMaster FM with(nolock) 
						on fm.FromEmailID=uct.FromEmailID		
					where RM.RequirementID=@NewRequirement					
			
			IF(@Email is not null)
				begin
					DECLARE @EmailNotificationToUserID INT
					exec usp_IU_EmailNotificationToUser 
						@EmailTo=@Email,
						@EmailBCC =NULL,
						@EmailCC =NULL,
						@EmailSubject ='Alerts for New Requirement',
						@EmailBody =@EmailBody,
						@FromEmailID =1,
						@SenderUserID=@CreatedOrModifiedBy,
						@ID = @EmailNotificationToUserID OUTPUT
				end
		END


	RETURN @ReqID
	
		
	END						
									  
	END TRY       
	BEGIN CATCH
			EXEC dbo.uspErrorHandling 
	END CATCH;
END

GO

