

CREATE PROCEDURE [dbo].[usp_Assessment_Marketing_Note] 
/*
Author		: Haresh
Updated On	: 15/10/2015
Description : Requirement Wise Candidate Assessment Details... 
Parameters	: Exec [usp_Assessment_Marketing_Note] 24,'1,2,3,15,12,25,252', 0,1
 */
(
	 @RequirementID int  = 0
	,@CandidateIDs VARCHAR(1000) = NULL
	,@UserID INT=0
	,@AccountType int=1 	
	)
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON

		
		create table #tblReturn (
			rowId int identity(1,1)
			,CandidateID INT
			--,RequirementID INT
			--,UserID int
			)
		
		DECLARE @minReq INT
		DECLARE @maxReq INT
		DECLARE @minCan INT
		DECLARE @maxCan INT
		DECLARE @CandidateID INT=0
		DECLARE @SelectionID INT
		Declare @ClientCoolingOffPeriod int
		Declare @EndDate datetime
		Declare @Clientid int

		DECLARE @tblCandidate TABLE (
			rowId INT
			,CandidateID INT
			)

		INSERT INTO @tblCandidate
		SELECT * FROM DelimitedSplit8K(@CandidateIDs, ',')

		--DELETE UNSUBSCRIBE AND BLACKLISTED CANDIDATE 

		DELETE FROM @tblCandidate WHERE CandidateID IN(
			SELECT CandidateID FROM  vw_FlagCandidateList)


		--Candidate Count
		SELECT @minCan = MIN(rowid), @maxCan = MAX(rowid)
		FROM @tblCandidate

		--SELECT @maxCan = MAX(rowid)
		--FROM @tblCandidate

		--Get Requirement's client and its cooling period.
			Select  @ClientCoolingOffPeriod=cm.CoolingOffPeriod
						,@Clientid=cm.ClientID 
							from RequirementMaster rm  WITH (NOLOCK) 
								inner join ClientMaster cm  WITH (NOLOCK)  on rm.ClientID=cm.ClientID 
								where rm.RequirementID=@RequirementID 
								and cm.CoolingOffPeriod is not null
			--Get Candidate and insert inselection
			WHILE (@minCan <= @maxCan)
			BEGIN
				SELECT @CandidateID = CandidateID
				FROM @tblCandidate
				WHERE rowId = @minCan
				
				IF(@CandidateID<>0)
					BEGIN
						--get count for candidate not rehireable.
						IF((SELECT Count(1) from CandidateNotRehireableTxn t WITH (NOLOCK) 
											  inner join RequirementMaster r WITH (NOLOCK) 
												On t.ClientID = r.ClientID 
											  inner join CandidateNotRehireable c WITH (NOLOCK) 
												On c.CandidateNotRehireableID = t.CandidateNotRehireableID  
											Where RequirementID = @RequirementID and CandidateID = @CandidateID)=0)
						BEGIN
						--get enddate for candidate for given requirment's client.
						Select @EndDate=MAX(ee.EmploymentExpectedEndDate)
										 from EmploymentEnd ee WITH (NOLOCK)
										inner join EmploymentOfferAcceptedTXN eot WITH (NOLOCK)  On ee.EmploymentOATXNID = eot.EmploymentOATXNID
										inner join OfferAcceptedTXN otxn WITH (NOLOCK)  On otxn.OfferAcceptedTXNID = eot.OfferAcceptedTXNID
										inner join MultipleSelection ms WITH (NOLOCK)  On ms.MultipleSelectionID = otxn.MultipleSelectionID
										inner join Selection s WITH (NOLOCK)  On s.SelectionID = ms.SelectionID
										inner join RequirementMaster rm WITH (NOLOCK)  On rm.RequirementID = s.RequirementID
										Where CandidateID = @CandidateID and rm.ClientID =@Clientid
										GROUP BY EE.EmploymentOATXNID,EE.ModifiedDate
						--check cooling period,enddate for client 
						IF( @EndDate IS NULL OR  DATEADD(month,isNull(@ClientCoolingOffPeriod,0),@EndDate)<=getdate())
							BEGIN
								insert into #tblReturn(CandidateID)
									values(@CandidateID)							
							END
						END
					END
				SET @CandidateID=0
				SET @minCan = @minCan + 1

			END
			

		--select @UserID=ParentUserID from UserMarketingSignature  WITH (NOLOCK) where USERID=@UserID and IsActive=1
		--check if user role id Search Associate then Default signature is RC Of requirement
		declare @RoleID int 
		select @RoleID=RoleID from UserMaster where UserID=@UserID
		print 'Role ID :'+str(@RoleID)
		print '@UserID:' +str(@UserID)
		IF( @RoleID=10 or @UserID=55 or @RoleID = 2)
		begin
			select @UserID = max(RAS.UserID)from RequirementAssignTxn RAS WITH(NOLOCK) 
									inner join UserMaster UM   WITH(NOLOCK) on UM.UserID=RAS.UserID
									where UM.IsActive=1 and RAS.IsRequirementAssignedActive=1 
								and RAS.RequirementID=@RequirementID
			
			
			print '@UserID:'+ str(@UserID)
								
		end
		--check from email ID of USER if Null then set default Email Account for Sending mail
		declare @FromEmailID int 

		select @FromEmailID=fem.FromEmailID from 
				UserMaster UM WITH (NOLOCK)	
				inner join UserCompanyTxn uct WITH (NOLOCK)	
					on uct.UserID=um.UserID and uct.ClientAccountTypeID=@AccountType
				left join FromEmailMaster FEM WITH (NOLOCK)
							 on FEM.ClientAccountTypeID=1
							and uct.FromEmailID=fem.FromEmailID
				Where UM.UserID= @UserID
		
		print '@FromEmailID:' +str(@FromEmailID)
		IF(@FromEmailID is null)
			BEGIN
				SET @FromEmailID=
					CASE WHEN @AccountType=1 THEN 
						1 
					ELSE 
						CASE WHEN  @AccountType=2 THEN 
								17
						ELSE
							1
						END
					END				
			END
			
			--check candidate is mareketing mail send or not
			declare @RemainingSendEmail varchar(4000)
			declare @SendEmail varchar(4000)
			declare @RemainingCandidateIDs varchar(4000)
			declare @SendCandidateIDs varchar(4000)
			
			declare @SendIDs varchar(4000)
			declare @RemainingIDs varchar(4000)
			declare @tblRemainingCandidate table(
				CandidateID INT
				,Email varchar(255)
				)
				insert into @tblRemainingCandidate
				SELECT distinct CM.CandidateID,cm.Email--,ETC.EmailToCandidateID ,ETC.EmailSentTypeID,ETC.RequirementID
						FROM CandidateMaster CM WITH(NOLOCK)
						inner join #tblReturn tt on tt.CandidateID=CM.CandidateID
						Left Outer JOIN EmailToCandidateTxn ECT WITH(NOLOCK)on ECT.CandidateID=CM.CandidateID 
						Left outer join EmailToCandidate ETC WITH(NOLOCK)on ETC.EmailToCandidateID =  ECT.EmailToCandidateID
						where ECT.CandidateID = tt.CandidateID and 
								ETC.RequirementID=@RequirementID
							   and ETC.EmailSentTypeID=2
						and cm.Email is not null

		
		select @SendEmail=STUFF((
						SELECT ';' + Email 
						FROM @tblRemainingCandidate
						FOR XML PATH('')), 1, 1, '')
		select @SendCandidateIDs=STUFF((
						SELECT ';' + convert(varchar,CandidateID )
						FROM @tblRemainingCandidate
						FOR XML PATH('')), 1, 1, '')

		select @RemainingSendEmail=STUFF((
						SELECT distinct ';' + cm.Email 
						FROM CandidateMaster CM WITH(NOLOCK)
						inner join #tblReturn tt on tt.CandidateID=CM.CandidateID
						left outer join  @tblRemainingCandidate trc on trc.CandidateID=tt.CandidateID
						where trc.CandidateID is null
						and cm.Email is not null
						FOR XML PATH('')), 1, 1, '')
		
		select @RemainingCandidateIDs=STUFF((
						SELECT distinct ';' + convert(varchar,cm.CandidateID )
						FROM CandidateMaster CM WITH(NOLOCK)
						inner join #tblReturn tt on tt.CandidateID=CM.CandidateID
						left outer join  @tblRemainingCandidate trc on trc.CandidateID=tt.CandidateID
						where trc.CandidateID is null and cm.Email is not null
						FOR XML PATH('')), 1, 1, '')

		
		print '@FromEmailID :'+ str(@FromEmailID)
		select RM.RequirementID
			   ,RM.RequirementCode
			   ,SubjectLine = CASE WHEN RM.SubjectLine IS NULL THEN
					RM.RequirementCode + ' - ' + JTM.JobTitleText + '-' +concat(nullif(CTM.CityName,''),+ ',' + SM.StateShortName)
					ELSE 
						RM.SubjectLine
					END
			   ,JTM.JobTitleText
			   ,rm.RequirementDuration
			   ,rm.RequirementJobDescription
			   ,RMN.RequirementMarketingNoteText
			   ,concat(nullif(CTM.CityName,''), + ', ' + SM.StateShortName) +' '+ZCM.ZIPCode as Location
			   ,DisplayUserName = UM.DisplayUserName 
			   ,DisplaySMTPName = case when FEM.ClientAccountTypeID = 2 then 'SourcePros' else UM.DisplayUserName end 
			   ,UM.Extension
			   ,Roles.RoleName
			   ,@RemainingSendEmail as RemainingSendEmail
			   ,@RemainingCandidateIDs as RemainingCandidateIDs
			   ,@SendEmail as SendEmail
			   ,@SendCandidateIDs as SendCandidateIDs
			   ,CMS.ServerName
				,CMS.Port
				,CMS.IsSSLRequired
				,CMS.IsActive as ServerActive
				,CMS.IsSMTPOrPOP3
				,fem.FromEmailID
				,fem.UserName
				,fem.Email as UserEmail
				,fem.[Password]
				,fem.IsActive as UserEmailActive
				,um.UserID
			from RequirementMaster rm  WITH (NOLOCK)
				inner join ClientMAster CmM WITH (NOLOCK)
					on CmM .ClientID=RM.ClientID 
				left outer join RequirementMarketingNote RMN  WITH (NOLOCK)
					on RMN.RequirementID=rm.RequirementID
				inner join JobTitleMaster JTM WITH (NOLOCK)
					on JTM.JobTitleID=rm.JobTitleID
				left outer join RequirementLocation RL WITH (NOLOCK)
					on RL.RequirementID=RM.RequirementID
				left outer join AddressMaster AD WITH (NOLOCK)
					on AD.AddressID=RL.AddressID
				left outer join ZIPCodeMaster ZCM WITH (NOLOCK)
					on ZCM.ZIPCodeID=AD.ZIPCodeID
				left outer join CityMaster CTM WITH (NOLOCK)	
					on CTM.CityID=ZCM.CityID
				left outer join StateMaster SM WITH (NOLOCK)
					on SM.StateID=CTM.StateID
				left outer join UserMaster UM WITH (NOLOCK)	
					on UM.UserID= @UserID
				left outer join RoleMaster Roles WITH (NOLOCK)
					on Roles.RoleID=UM.RoleID
				left outer join FromEmailMaster FEM WITH (NOLOCK)
					on fem.FromEmailID=@FromEmailID and FEM.ClientAccountTypeID=@AccountType
				left outer join CompanyServerMaster CMS WITH (NOLOCK)
					on CMS.CompanyServerID=fem.CompanyServerID
			where  RM.RequirementID=@RequirementID and CmM.ClientAccountTypeID=@AccountType
			drop table #tblReturn
	END TRY

	BEGIN CATCH
		EXEC uspErrorHandling
	END CATCH;
END

GO

