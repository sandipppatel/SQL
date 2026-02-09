CREATE PROCEDURE [dbo].[Usp_SC_Job_PartnerJobApplicationStatus]        
-- =============================================        
-- Author:  Sandip Patel.
-- Create date: 2025-11-19        
-- Description: An automated email/SMS is sent to RW members who have not updated their job application statuses within 7 days. 
-- Peremeters: 
-- EXEC [Usp_SC_Job_PartnerJobApplicationStatus]  
-- =============================================      
/*      
Change History      
Srno    Updated date         User            DESC
*/
AS
BEGIN
BEGIN TRY     
 SET NOCOUNT ON;   

	DROP TABLE IF EXISTS #CandList
	CREATE TABLE #CandList(ID INT IDENTITY(1,1), CandidateID INT, RequirementID  INT, UserID INT)

	Insert into #CandList(CandidateID, RequirementID, UserID)
	SELECT S.CandidateId, S.RequirementID, ms.UserID
		FROM MultipleSelection MS WITH (NOLOCK)
					INNER JOIN dbo.SingleSelection SS WITH (NOLOCK) ON SS.SelectionID = MS.SelectionID
					INNER JOIN Selection S WITH(NOLOCK) ON S.SelectionID=MS.SelectionID
					INNER JOIN RequirementMaster RM WITH(NOLOCK) ON RM.RequirementID=S.RequirementID
					INNER JOIN CandidateMaster CM WITH(NOLOCK) ON cm.CandidateId = S.CandidateId
					LEFT OUTER JOIN RequirementStatusTxn RST WITH (NOLOCK) ON RST.RequirementID = RM.RequirementID
					LEFT OUTER JOIN StatusMaster SM WITH (NOLOCK) ON SM.StatusID = RST.StatusID
					WHERE Ms.CompanyID = 1
						AND MS.ActionTaken = 1
						AND DATEDIFF(day,MS.ActionTakenDate, GETDATE()) = 7
						AND SS.ActionID <= 1
				 

	--Insert into #CandList(CandidateID,FirstName)
	--Select CM.CandidateId, Cm.FirstName from CandidateMaster CM WITH(NOLOCK) 
	--where DATEDIFF(day,CM.ProfileUpdatedOn, GETDATE()) = 7
	--And Not Exists(Select 1 from selection s WITH(NOLOCK) Where s.CandidateID = cm.CandidateID)


	DECLARE @min int = 1, @max int = 0, @TemplateID INT  = 0, @SMSShortURL NVarchar(200) ='', @ShortURL NVarchar(200) ='',
		@TemplateSubject varchar(2000) = '', @TemplateBody NVARCHAR(max) = '', @TemplateName Varchar(100) = ''

	Select @max = max(ID) from #CandList
	Select @TemplateID = KeyValue from AppConfig WITH(NOLOCK) Where KeyText = 'Partner Job Application Status Update'
	Select @ShortURL = KeyValue from AppConfig WITH(NOLOCK) Where KeyText = 'UpdateMyApplications'
	Select @SMSShortURL = KeyValue from AppConfig WITH(NOLOCK) Where KeyText = 'UpdateMyApplications URL for SMS'
	--Select * from AppConfig WITH(NOLOCK) Where KeyText = 'Partner Job Application Status Update'

	Select @TemplateSubject  = ViewName, 
			@TemplateBody = ViewContent  
		from ViewMaster WITH(NOLOCK) Where ViewID = @TemplateID




	WHILE @min <= @max
	BEGIN
		DECLARE @CID int = 0, @RID int = 0, @UID INT = 0, @FromEmailID  int = 0,
		@FName Varchar(150) = '',@EmailToCandidateID INT = 0, @EmailTo Varchar(150) = '', 
		@SMSNumber Varchar(15) = '',@SMSBody Varchar(150) = '', @CountryCode varchar(5) = '1',
		@CompanyID INT  = 0, @JobTitle varchar(150) = ''

	 

		------------------------------------------------------------------------------------------------------
		------------- Email Notification sent to Candidate 
		------------------------------------------------------------------------------------------------------

		SELECT @CID = t.CandidateID, @FName= CM.FirstName, 
				@EmailTo = 'sandippatel@rangam.com', --CM.Email, 
				@RID = t.RequirementID, 
				@UID = t.UserID, @FromEmailID = fem.FromEmailID, @SMSNumber = ISNULL(ISNULL(CM.Mobile, CM.Home),''),
				@CountryCode = Cnt.CountryCode, @CompanyID = CM.CompanyID, @JobTitle  = JTM.JobTitleText
			from #CandList t INNER JOIN CandidateMaster CM WITH(NOLOCK) ON T.CandidateID = CM.CandidateID
			LEFT JOIN FromEmailMaster FEM WITH(NOLOCK) ON FEM.UserID= t.UserID 
			LEFT JOIN CountryMaster Cnt WITH(NOLOCK) ON Cnt.CountryID = CM.CountryID
			LEFT JOIN RequirementMaster RM WITH(NOLOCK) ON t.RequirementID = RM.RequirementID
			LEFT JOIN JobTitleMaster JTM WITH(NOLOCK) ON JTM.JobTitleID = rm.JobTitleID
			Where ID = @min

 
		SELECT @TemplateBody = Replace(Replace (@TemplateBody, '#FirstName#', ISNULL(@FName,'')), '#UpdateMyApplications#', ISNULL(@ShortURL,'#UpdateMyApplications#'))
		SELECT @TemplateSubject = REPLACE(@TemplateSubject, '#JobTitle#', ISNULL(@JobTitle,''));
		INSERT INTO [dbo].[EmailToCandidate]
			  ( 
				  [FromEmailID]
				 ,[EmailTo]
				 ,[EmailSubject]
				 ,[EmailBody]
				 ,[EmailSentDate]
				 ,[EmailSentTypeID]
				 ,[RequirementID]
				 ,[UserID] 
			  )  
		 VALUES 
			  (            
				 @FromEmailID 
				,RTRIM(LTRIM(@EmailTo))
				,RTRIM(LTRIM(@TemplateSubject))
				,RTRIM(LTRIM(@TemplateBody))
				,GETDATE()
				,1 ------ Activity Based Follow Up 
				,@RID 
				,@UID
			  ) 
	

		Set  @EmailToCandidateID =  IDENT_CURRENT('EmailToCandidate') 
	
		IF @EmailToCandidateID > 0 
		BEGIN
			---------------   Insert into Email To Candidate and Replica Table.
				IF (@CID > 0 )
					BEGIN
						INSERT INTO [dbo].[EmailToCandidateTxn](EmailToCandidateID,CandidateID)  
						VALUES (@EmailToCandidateID,@CID) 
					END
			EXEC usp_IU_Replica_EmailToCandidate @EmailToCandidateID
		END



		------------------------------------------------------------------------------------------------------
		------------- SMS Notification sent to Candidate 
		------------------------------------------------------------------------------------------------------
		SELECT @SMSBody = 'Hi '+ ISNULL(@FName,'') +', help us track your job application progress. Update your job status here:'+ ISNULL(@SMSShortURL,'') +' - RangamWorks'
		SET @SMSNumber = Replace(Replace(@SMSNumber,'-',''), ' ','');
		SET @SMSNumber = CASE WHEN LEN(@SMSNumber) = 11 THEN SUBSTRING(@SMSNumber,2,11) ELSE @SMSNumber END
	
		IF(LEN(@SMSNumber)=10) AND ISNULL(@SMSBody,'') <> '' 
		BEGIN 

			--Select '---- Send SMS -----', @SMSNumber as SMSNumber, @SMSBody as SMSBody
			INSERT INTO dbo.[SMSMaster] (
					SMSBody
					,SMSNumber
					,SMSDateTime
					,SMSStatus
					,IsSMSReceiveOrSend
					,CandidateID
					,RequirementID
					,UserID
					,ActionID
					,CompanyID
					)
				VALUES (
					@SMSBody
					,CONCAT(@CountryCode,Replace(@SMSNumber,'-',''))
					,GETDATE()
					,1
					,1
					,@CID
					,@RID
					,@UID
					,1
					,@CompanyID
				);

		END

		SET @min = @min + 1;
	END
  
  END TRY      
  BEGIN CATCH      
	EXEC uspErrorHandling;      
  END CATCH;  

END

GO

