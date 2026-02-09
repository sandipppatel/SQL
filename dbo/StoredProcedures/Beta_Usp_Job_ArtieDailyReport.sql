
CREATE PROCEDURE [dbo].[Beta_Usp_Job_ArtieDailyReport]	
/*
	Author		: Sandip Patel
	Create date	: 04-Sept-2023
	Description	: [Beta_Usp_Job_ArtieDailyReport]
	Parameters	: //Will provide you param soon	
	----------------------------------------------------
	Changed History
	-----------------------------------------------------
	SrNo		Changed date		Chaanged By			Desc
	1			11-Sept-2023		Sandip Patel		Write a logic to skipp email while no record found.
	2			15-Sept-2023		Sandip Patel		Add Quarterly Summary Code to sent Daily and Quarterly Summary sent to nish sir or Deepali
	3			30-Nov-2023			Sandip Patel		Remove DAta filter on Requirement createddate under grouping section.
    4           26 April 2025       Sunil Jadhav        Made Email recipients dynamic with Appconfig reference   
*/
AS
BEGIN
	BEGIN TRY
        SET NOCOUNT ON;


		IF OBJECT_ID('Tempdb..#ReqAction') IS NOT NULL 
		BEGIN
			DROP TABLE #ReqAction;
		END
		IF OBJECT_ID('Tempdb..#Reqs') IS NOT NULL 
		BEGIN
			DROP TABLE #Reqs;
		END

		DECLARE @StartDate DATETIME = NULL,  @EndDate DATETIME = NULL, @DTSubject DateTime  = NULl;

		if (DATENAME(DW,Getdate()) in ('Saturday','Sunday'))
		BEGIN
			Return;
		END
		if (DATENAME(DW,Getdate()) ='Monday')
		BEGIN
			SELECT @StartDate  = cast(DateAdd(DAY, -3, Getdate()) as date), @EndDate   = CAST(Getdate() as Date)
		END 
		ELSE
		BEGIN
			SELECT @StartDate   = cast(DateAdd(DAY, -1, Getdate()) as date), @EndDate   = CAST(Getdate() as Date)
		END

		--Select @StartDate = '2023-11-29', @EndDate = '2023-11-29'
		SET @DTSubject = @StartDate;

		;With ArtiesAssessment as (
			SELECT S.SelectionID, S.CandidateID, S.RequirementID, MS.Userid, CAST(Ms.ActionTakenDate as DATE) ActionTakenDate
			 FROM MultipleSelection AS MS WITH (NOLOCK)
							INNER JOIN dbo.SingleSelection AS SS WITH (NOLOCK) ON SS.SelectionID = MS.SelectionID
							INNER JOIN Selection S WITH(NOLOCK) ON S.SelectionID=MS.SelectionID				
							WHERE MS.ActionTaken >= 1 
								AND MS.Userid in(1582, 1560) 
								AND Year(Ms.ActionTakenDate) >= 2021
								AND CAST(Ms.ActionTakenDate as DATE) BETWEEN CAST(@StartDate as Date) and CAST(@EndDate as DATE)
		)
		Select *, TotalCallsSetBySA =(
									SELECT COUNT(SubS.PriorityID)
										FROM Selection SubS WITH (NOLOCK) 								
									WHERE SubS.PriorityID = 1
										 AND SubS.CandidateID = A.CandidateID
										 AND SubS.RequirementID = A.RequirementID
								 )
		,CallsMadeByTRTL =(
								SELECT COUNT(DISTINCT cct.CandidateID)
										FROM CandidateCallConversationTxn cct WITH (NOLOCK)
											INNER JOIN Selection SubS WITH (NOLOCK) 
												ON SubS.CandidateID=cct.CandidateID
													AND SubS.RequirementID=cct.RequirementID
										WHERE SubS.PriorityID = 1
											AND SubS.RequirementID =A.RequirementID
											AND SubS.CandidateID=A.CandidateID	
								 )
		,EmailSent=(SELECT COUNT(etc.EmailToCandidateID)
            							FROM  EmailToCandidate etc WITH (NOLOCK) 
											INNER JOIN EmailToCandidateTxn ECT WITH(NOLOCK) 
												ON ETC.EmailToCandidateID = ECT.EmailToCandidateID
            								WHERE etc.UserID = A.UserID  
												AND etc.RequirementID=A.RequirementID
												AND ECT.CandidateID=A.CandidateID	
											)
		,Assessment = 1
		,Submission=(SELECT COUNT(1) FROM MultipleSelection ms WITH (NOLOCK) 
										INNER JOIN SubmissionTXN stxn WITH (NOLOCK) 
											ON ms.MultipleSelectionID = stxn.MultipleSelectionID 
										INNER JOIN SubmissionMaster subm WITH (NOLOCK) 
											ON stxn.SubmissionID = subm.SubmissionID
										INNER JOIN Selection s WITH (NOLOCK) 
											ON s.SelectionID = ms.SelectionID
								WHERE ms.ActionTaken = 3 AND subm.SubmissionStatus = 2
									AND S.CandidateID  = A.CandidateID AND S.RequirementID  = A.RequirementID
								)
		,Shortlist=(SELECT COUNT(1) FROM MultipleSelection ms WITH (NOLOCK) 
										INNER JOIN ShortlistedMaster stxn WITH (NOLOCK) 
											ON ms.MultipleSelectionID = stxn.MultipleSelectionID 
								WHERE ms.ActionTaken = 4 
									AND ms.selectionid = A.selectionid
								)
		,Interview=(SELECT COUNT(1) FROM MultipleSelection ms WITH (NOLOCK) 
										INNER JOIN InterviewTXN ITXN WITH (NOLOCK) ON MS.MultipleSelectionID = ITXN.MultipleSelectionID
										INNER JOIN InterviewMaster IM WITH (NOLOCK) ON ITXN.InterviewID = IM.InterviewID
										INNER JOIN Selection s WITH (NOLOCK) 
											ON s.SelectionID = ms.SelectionID
								WHERE ms.ActionTaken = 5
									AND S.CandidateID  = A.CandidateID 
									AND S.RequirementID  = A.RequirementID)
		,Hired =(SELECT COUNT(1) FROM MultipleSelection ms WITH (NOLOCK) 
 										INNER JOIN dbo.OfferAcceptedTxn AS OAT WITH (NOLOCK) ON OAT.MultipleSelectionID = MS.MultipleSelectionID
										INNER JOIN dbo.OfferAcceptedMaster AS OAM WITH (NOLOCK) ON OAM.OfferAcceptedID = OAT.OfferAcceptedID
										INNER JOIN Selection s WITH (NOLOCK) 
											ON s.SelectionID = ms.SelectionID
								WHERE ms.ActionTaken = 7
									AND S.CandidateID  = A.CandidateID 
									AND S.RequirementID  = A.RequirementID)
		,TotalReadEmails = (Select Count(1) 
									from EmailToCandidateTxn ECT4 WITH(NOLOCK)
									INNER JOIN EmailToCandidate EC4 WITH(NOLOCK) on ECT4.EmailToCandidateID = EC4.EmailToCandidateID
									Left JOIN EmailToCandidateReadFlag ECR4 WITH(NOLOCK) ON ECT4.EmailToCandidateTxnID = ECR4.EmailToCandidateTxnID
									where EC4.RequirementID = A.RequirementID and ECT4.CandidateID = A.CandidateID
									and ECR4.EmailReadDate is not null 
									AND EC4.Userid = A.Userid),
		TotalReply = (Select Count(1) as TotalReply
									from EmailSendReceiveTxn ESR3 WITH(NOLOCK)
									INNER JOIN EmailToCandidateTxn ETCT3 WITH(NOLOCK) ON ESR3.EmailToCandidateTxnID = ETCT3.EmailToCandidateTxnID
									INNER JOIN EmailToCandidate EC3 WITH(NOLOCK) ON EC3.EmailToCandidateID = ETCT3.EmailToCandidateID
									where  EC3.RequirementID = A.RequirementID   and ETCT3.CandidateID = A.CandidateID
									AND EC3.Userid = A.Userid)
		,TotalCallDone =  ( SELECT top 1 
												CASE WHEN (SELECT TOP 1 CandidateCallConversationDate from CandidateCallConversationTxn Where CandidateID = ss1.CandidateID and requirementID = ss1.requirementID) >= 
												  dateadd(minute,-30, CONCAT(convert(varchar(10) ,StartDate) ,' ', convert(varchar(12), StartTime)) )
												 
												  THEN 1 ELSE 0 END  

												  FROM EventsCalendar EC1 WITH(NOLOCK)
																INNER JOIN EventsInvitation EI1 WITH(NOLOCK) ON EI1.EventsCalendarID = EC1.EventsCalendarID
																INNER JOIN EventsFollowUp EF1 WITH(NOLOCK) ON EF1.EventsCalendarID = EC1.EventsCalendarID
																INNER JOIN Selection SS1 WITH(NOLOCK) ON SS1.SelectionID = EF1.SelectionID
																INNER JOIN FollowUpTypeMaster FTM1 WITH(NOLOCK) ON FTM1.FollowUpTypeID = EF1.FollowUpTypeID	
																INNER JOIN MultipleSelection MS1 WITH(NOLOCK) ON  MS1.SelectionID = SS1.SelectionID		
																WHERE MS1.ActionTaken= 1 and MS1.Userid in(A.Userid)  
																	AND MS1.SelectionID = A.SelectionID
																	AND SS1.CandidateID = A.CandidateID AND SS1.RequirementID = A.RequirementID 
																	Order by EC1.EventsCalendarID desc
							)
		,TotalCallSchedule =(SELECT Count(1)
									FROM EventsCalendar EC2 WITH(NOLOCK)
									Inner Join EventsFollowUp EF2 WITH(NOLOCK) ON EF2.EventsCalendarID = EC2.EventsCalendarID
									Inner Join Selection SS2 WITH(NOLOCK) ON SS2.SelectionID = EF2.SelectionID
									INNER JOIN FollowUpTypeMaster FTM2 WITH(NOLOCK) ON FTM2.FollowUpTypeID = EF2.FollowUpTypeID
									INNER JOIN MultipleSelection MS2 WITH(NOLOCK) ON MS2.SelectionID = SS2.SelectionID
									WHERE MS2.ActionTaken= 1  
									AND SS2.RequirementID = A.RequirementID
									AND SS2.CandidateID = A.CandidateID
									)
				INTO #ReqAction
		from ArtiesAssessment A WITH(NOLOCK)

 
		--Select * from #ReqAction

		
		Select ClientName as [Client] , Count(distinct RA.requirementID) [Jobs], SUM(RA.EmailSent) [Email Sent], Sum(TotalReadEmails) [Total Read Emails], Sum(TotalReply) [Total Reply]
		, SUM(Assessment) as Assessment
		--, Sum(RA.Submission) as Submission, SUM(RA.Shortlist) as Shortlist, SUM(RA.Interview) as Interview, SUM(Hired) as Hired
			INTO #Reqs
		from #ReqAction RA
		INNER JOIN DBO.RequirementMaster RM WITH (NOLOCK) ON RA.RequirementID = RM.RequirementID	
		INNER JOIN ClientMaster CM WITH (NOLOCK) ON CM.ClientID = RM.ClientID
		Group by CM.ClientName having Count(distinct RA.requirementID) > 0 
		Order by CM.ClientName;

		DROP TABLE #ReqAction;	

		-------------------------------------------------------------------------------------------------------------------
		------------Start Quarter Wise summary
		SELECT @StartDate = DATEADD(qq,DATEDIFF(qq,0,GETDATE()),0) 

		SELECT @EndDate = DATEADD(qq,DATEDIFF(qq,-1,GETDATE()),-1)

		--Select @StartDate  , @EndDate  
		
		IF OBJECT_ID('Tempdb..#ReqAction1') IS NOT NULL 
		BEGIN
			DROP TABLE #ReqAction1;
		END
		IF OBJECT_ID('Tempdb..#ReqsQuarter') IS NOT NULL 
		BEGIN
			DROP TABLE #ReqsQuarter;
		END;

		-------------Select * from UserMaster Where Userid in(1582, 1560) 

		;With ArtiesAssessment as (
			SELECT S.SelectionID, S.CandidateID, S.RequirementID, MS.Userid, CAST(Ms.ActionTakenDate as DATE) ActionTakenDate
			 FROM MultipleSelection AS MS WITH (NOLOCK)
							INNER JOIN dbo.SingleSelection AS SS WITH (NOLOCK) ON SS.SelectionID = MS.SelectionID
							INNER JOIN Selection S WITH(NOLOCK) ON S.SelectionID=MS.SelectionID				
							WHERE MS.ActionTaken >= 1 
								AND MS.Userid in(1582, 1560) 
								AND Year(Ms.ActionTakenDate) >= 2021
								AND CAST(Ms.ActionTakenDate as DATE) BETWEEN CAST(@StartDate as Date) and CAST(@EndDate as DATE)
		)
		Select *, TotalCallsSetBySA =(
									SELECT COUNT(SubS.PriorityID)
										FROM Selection SubS WITH (NOLOCK) 								
									WHERE SubS.PriorityID = 1
										 AND SubS.CandidateID = A.CandidateID
										 AND SubS.RequirementID = A.RequirementID
								 )
		,CallsMadeByTRTL =(
								SELECT COUNT(DISTINCT cct.CandidateID)
										FROM CandidateCallConversationTxn cct WITH (NOLOCK)
											INNER JOIN Selection SubS WITH (NOLOCK) 
												ON SubS.CandidateID=cct.CandidateID
													AND SubS.RequirementID=cct.RequirementID
										WHERE SubS.PriorityID = 1
											AND SubS.RequirementID =A.RequirementID
											AND SubS.CandidateID=A.CandidateID	
								 )
		,EmailSent=(SELECT COUNT(etc.EmailToCandidateID)
            							FROM  EmailToCandidate etc WITH (NOLOCK) 
											INNER JOIN EmailToCandidateTxn ECT WITH(NOLOCK) 
												ON ETC.EmailToCandidateID = ECT.EmailToCandidateID
            								WHERE etc.UserID = A.UserID  
												AND etc.RequirementID=A.RequirementID
												AND ECT.CandidateID=A.CandidateID	
											)
		,Assessment = 1
		,Submission=(SELECT COUNT(1) FROM MultipleSelection ms WITH (NOLOCK) 
										INNER JOIN SubmissionTXN stxn WITH (NOLOCK) 
											ON ms.MultipleSelectionID = stxn.MultipleSelectionID 
										INNER JOIN SubmissionMaster subm WITH (NOLOCK) 
											ON stxn.SubmissionID = subm.SubmissionID
										INNER JOIN Selection s WITH (NOLOCK) 
											ON s.SelectionID = ms.SelectionID
								WHERE ms.ActionTaken = 3 AND subm.SubmissionStatus = 2
									AND S.CandidateID  = A.CandidateID AND S.RequirementID  = A.RequirementID
								)
		,Shortlist=(SELECT COUNT(1) FROM MultipleSelection ms WITH (NOLOCK) 
										INNER JOIN ShortlistedMaster stxn WITH (NOLOCK) 
											ON ms.MultipleSelectionID = stxn.MultipleSelectionID 
								WHERE ms.ActionTaken = 4 
									AND ms.selectionid = A.selectionid
								)
		,Interview=(SELECT COUNT(1) FROM MultipleSelection ms WITH (NOLOCK) 
										INNER JOIN InterviewTXN ITXN WITH (NOLOCK) ON MS.MultipleSelectionID = ITXN.MultipleSelectionID
										INNER JOIN InterviewMaster IM WITH (NOLOCK) ON ITXN.InterviewID = IM.InterviewID
										INNER JOIN Selection s WITH (NOLOCK) 
											ON s.SelectionID = ms.SelectionID
								WHERE ms.ActionTaken = 5
									AND S.CandidateID  = A.CandidateID 
									AND S.RequirementID  = A.RequirementID)
		,Hired =(SELECT COUNT(1) FROM MultipleSelection ms WITH (NOLOCK) 
 										INNER JOIN dbo.OfferAcceptedTxn AS OAT WITH (NOLOCK) ON OAT.MultipleSelectionID = MS.MultipleSelectionID
										INNER JOIN dbo.OfferAcceptedMaster AS OAM WITH (NOLOCK) ON OAM.OfferAcceptedID = OAT.OfferAcceptedID
										INNER JOIN Selection s WITH (NOLOCK) 
											ON s.SelectionID = ms.SelectionID
								WHERE ms.ActionTaken = 7
									AND S.CandidateID  = A.CandidateID 
									AND S.RequirementID  = A.RequirementID)
		,TotalReadEmails = (Select Count(1) 
									from EmailToCandidateTxn ECT4 WITH(NOLOCK)
									INNER JOIN EmailToCandidate EC4 WITH(NOLOCK) on ECT4.EmailToCandidateID = EC4.EmailToCandidateID
									Left JOIN EmailToCandidateReadFlag ECR4 WITH(NOLOCK) ON ECT4.EmailToCandidateTxnID = ECR4.EmailToCandidateTxnID
									where EC4.RequirementID = A.RequirementID and ECT4.CandidateID = A.CandidateID
									and ECR4.EmailReadDate is not null 
									AND EC4.Userid = A.Userid),
		TotalReply = (Select Count(1) as TotalReply
									from EmailSendReceiveTxn ESR3 WITH(NOLOCK)
									INNER JOIN EmailToCandidateTxn ETCT3 WITH(NOLOCK) ON ESR3.EmailToCandidateTxnID = ETCT3.EmailToCandidateTxnID
									INNER JOIN EmailToCandidate EC3 WITH(NOLOCK) ON EC3.EmailToCandidateID = ETCT3.EmailToCandidateID
									where  EC3.RequirementID = A.RequirementID   and ETCT3.CandidateID = A.CandidateID
									AND EC3.Userid = A.Userid)
		,TotalCallDone =  ( SELECT top 1 
												CASE WHEN (SELECT TOP 1 CandidateCallConversationDate from CandidateCallConversationTxn Where CandidateID = ss1.CandidateID and requirementID = ss1.requirementID) >= 
												  dateadd(minute,-30, CONCAT(convert(varchar(10) ,StartDate) ,' ', convert(varchar(12), StartTime)) )
												 
												  THEN 1 ELSE 0 END  

												  FROM EventsCalendar EC1 WITH(NOLOCK)
																INNER JOIN EventsInvitation EI1 WITH(NOLOCK) ON EI1.EventsCalendarID = EC1.EventsCalendarID
																INNER JOIN EventsFollowUp EF1 WITH(NOLOCK) ON EF1.EventsCalendarID = EC1.EventsCalendarID
																INNER JOIN Selection SS1 WITH(NOLOCK) ON SS1.SelectionID = EF1.SelectionID
																INNER JOIN FollowUpTypeMaster FTM1 WITH(NOLOCK) ON FTM1.FollowUpTypeID = EF1.FollowUpTypeID	
																INNER JOIN MultipleSelection MS1 WITH(NOLOCK) ON  MS1.SelectionID = SS1.SelectionID		
																WHERE MS1.ActionTaken= 1 and MS1.Userid in(A.Userid)  
																	AND MS1.SelectionID = A.SelectionID
																	AND SS1.CandidateID = A.CandidateID AND SS1.RequirementID = A.RequirementID 
																	Order by EC1.EventsCalendarID desc
							)
		,TotalCallSchedule =(SELECT Count(1)
									FROM EventsCalendar EC2 WITH(NOLOCK)
									Inner Join EventsFollowUp EF2 WITH(NOLOCK) ON EF2.EventsCalendarID = EC2.EventsCalendarID
									Inner Join Selection SS2 WITH(NOLOCK) ON SS2.SelectionID = EF2.SelectionID
									INNER JOIN FollowUpTypeMaster FTM2 WITH(NOLOCK) ON FTM2.FollowUpTypeID = EF2.FollowUpTypeID
									INNER JOIN MultipleSelection MS2 WITH(NOLOCK) ON MS2.SelectionID = SS2.SelectionID
									WHERE MS2.ActionTaken= 1  
									AND SS2.RequirementID = A.RequirementID
									AND SS2.CandidateID = A.CandidateID
									)
				INTO #ReqAction1
		from ArtiesAssessment A WITH(NOLOCK)

 
		--Select * from #ReqAction1

		 
		Select CM.ClientName as [Client], Count(distinct RA.requirementID) [Jobs], Sum(RA.Submission) as Submission, SUM(RA.Shortlist) as Shortlist, SUM(RA.Interview) as Interview, SUM(Hired) as Hired
			INTO #ReqsQuarter
		from #ReqAction1 RA 
		INNER JOIN DBO.RequirementMaster RM WITH (NOLOCK) ON RM.RequirementID = RA.RequirementID
		INNER JOIN ClientMaster CM WITH (NOLOCK) ON CM.ClientID = RM.ClientID
		Group by CM.ClientName having Count(distinct RA.requirementID) > 0  and  Sum(RA.Submission) > 0 
		Order by CM.ClientName;

		DECLARE @CurrentQtrText varchar(105) = CONCAT('( ' ,DATENAME(month, @StartDate),' - ',  DATENAME(month, @EndDate),' ', CAST(Year(@StartDate) as varchar(4)) ,' )')
		DROP TABLE #ReqAction1;
		------------End Quarter Wise summary


		---------------------Start Email Generate -------------------------------------
		----Select * from #Reqs
		DECLARE @SubjectLine VARCHAR(MAX)= '', @MarketingBody VARCHAR(MAX)= '', @FromEmailID INT= 0;
        DECLARE @UName VARCHAR(50), @FromEmail VARCHAR(255), @CandidateEmailTo VARCHAR(255), @EmailToCandidateID INT  = 0, @TableStyle VARCHAR(max);
		
		
		IF EXISTS(Select 1 from #Reqs)
		BEGIN
		
			SELECT @MarketingBody = TemplateFile, @SubjectLine =  TemplateTitle
					FROM TemplateMaster TM WITH (NOLOCK)
						WHERE TM.TemplateID = 127  

		  IF @CurrentQtrText is not null and @CurrentQtrText <> ''
		  BEGIN
			SET @MarketingBody = Replace(@MarketingBody, '#Qtr#', @CurrentQtrText)
		  END
		  ELSE
		  BEGIN
			SET @MarketingBody = Replace(@MarketingBody, '#Qtr#', '')
		  END

		   DECLARE @columnslist NVARCHAR (1000) = ''
		   DECLARE @headerlist NVARCHAR (1000) = ''
		   DECLARE @restOfQuery NVARCHAR (2000) = ''
		   DECLARE @DynTSQL NVARCHAR (4000) = N''
		   DECLARE @FROMPOS INT
		   DECLARE @SQLQuery NVARCHAR(3000) = 'Select * from #Reqs'

     DECLARE @EmailTo VARCHAR(1000)=(SELECT KeyValue FROM AppConfig WITH (NOLOCK) WHERE KeyText ='ArtieDailyReportEmailTo'),
		     @EmailBCC VARCHAR(1000)=(SELECT KeyValue FROM AppConfig WITH (NOLOCK) WHERE KeyText ='ArtieDailyReportEmailBCC'),
			 @EmailCC VARCHAR(1000)=(SELECT KeyValue FROM AppConfig WITH (NOLOCK) WHERE KeyText ='ArtieDailyReportEmailCC'),
			 @BulkImportEmailTo VARCHAR(1000)=(SELECT KeyValue FROM AppConfig WITH (NOLOCK) WHERE KeyText ='BulkImport-VerifyProfileSourceEmailTo')


		   SELECT  @headerlist += 'ISNULL (''' + NAME + ''',' + '''' + ' ' + '''' + ')' + ','
				 FROM
				  sys.dm_exec_describe_first_result_set(@SQLQuery, NULL, 0)


		   SELECT @columnslist += 'ISNULL ([' + NAME + '],' + '''' + ' ' + '''' + ')' + ','
		   FROM sys.dm_exec_describe_first_result_set(@SQLQuery, NULL, 0)

		   SET @columnslist = left (@columnslist, Len (@columnslist) - 1) 
		   SET @headerlist = LEFT(@headerlist, LEN (@headerlist) - 1) -- trim the last comma from the list
		   SET @FROMPOS = CHARINDEX ('FROM', @SQLQuery, 1)
		   SET @restOfQuery = SUBSTRING(@SQLQuery, @FROMPOS, LEN(@SQLQuery) - @FROMPOS + 1)
		   SET @columnslist = Replace (@columnslist, '),', ') as TD,')
		   SET @headerlist = Replace (@headerlist, '),', ') as th,')
		   SET @headerlist += ' as th'
		   SET @columnslist += ' as TD'
		   SET @DynTSQL = CONCAT (
				 'SELECT CONVERT(NVARCHAR(MAX), (SELECT   
				  (SELECT ' 
				   ,@headerlist
				   , ' '
				   ,' FOR XML RAW(''tr''), ELEMENTS, TYPE) AS ''thead'','
				   ,' ( SELECT '
				   ,  @columnslist
					 ,' '
					 ,@restOfQuery
					,' FOR XML RAW (''tr''), ELEMENTS, TYPE) AS ''tbody''',
					' FOR XML PATH (''''), ROOT (''table'')))'
				   )

			
		   DECLARE @RSL TABLE(RSLstr Varchar(4000))
			
		   INSERT INTO @RSL(RSLstr)
		   EXEC (@DynTSQL)

		  			SET @TableStyle = REPLACE(REPLACE(REPLACE(REPLACE(ISNULL((Select RSLstr FROM @RSL),''),'<table>','<table border="1" style="text-align:left;font-family: Calibri,Arial,Helvetica,sans-serif;border-collapse: collapse; border: 1px solid #f5f5f5;"')
											,'<th>','<th style="padding: 10px 20px;">')
											,'<td>','<td style="padding: 10px 20px;">')
											,'<thead><tr>','<tbody><tr style="background: #eb4737;color: #fff;">')
					SET @MarketingBody = REPLACE(@MarketingBody, '#SQLResult#',@TableStyle)


		--Select RSLstr FROM @RSL
		-------------------------------------------------------------------------------------------------
		--Select * from #ReqsQuarter

		SET @SQLQuery  = 'Select * from #ReqsQuarter'
		SELECT @headerlist = '', @columnslist = '', @DynTSQL = '';

		   SELECT  @headerlist += 'ISNULL (''' + NAME + ''',' + '''' + ' ' + '''' + ')' + ','
				 FROM 
				  sys.dm_exec_describe_first_result_set(@SQLQuery, NULL, 0)


		   SELECT @columnslist += 'ISNULL ([' + NAME + '],' + '''' + ' ' + '''' + ')' + ','
		   FROM sys.dm_exec_describe_first_result_set(@SQLQuery, NULL, 0)

		   SET @columnslist = left (@columnslist, Len (@columnslist) - 1) 
		   SET @headerlist = LEFT(@headerlist, LEN (@headerlist) - 1) -- trim the last comma from the list
		   SET @FROMPOS = CHARINDEX ('FROM', @SQLQuery, 1)
		   SET @restOfQuery = SUBSTRING(@SQLQuery, @FROMPOS, LEN(@SQLQuery) - @FROMPOS + 1)
		   SET @columnslist = Replace (@columnslist, '),', ') as TD,')
		   SET @headerlist = Replace (@headerlist, '),', ') as th,')
		   SET @headerlist += ' as th'
		   SET @columnslist += ' as TD'
		   SET @DynTSQL = CONCAT (
				 'SELECT CONVERT(NVARCHAR(MAX), (SELECT   
				  (SELECT ' 
				   ,@headerlist
				   , ' '
				   ,' FOR XML RAW(''tr''), ELEMENTS, TYPE) AS ''thead'','
				   ,' ( SELECT '
				   ,  @columnslist
					 ,' '
					 ,@restOfQuery
					,' FOR XML RAW (''tr''), ELEMENTS, TYPE) AS ''tbody''',
					' FOR XML PATH (''''), ROOT (''table'')))'
				   )

			
		   -------Select @DynTSQL
		   DECLARE @RSLQtr TABLE(RSLstr1 Varchar(8000))
			
		   INSERT INTO @RSLQtr(RSLstr1)
		   EXEC (@DynTSQL)


		  			SET @TableStyle = REPLACE(REPLACE(REPLACE(REPLACE(ISNULL((Select RSLstr1 FROM @RSLQtr),''),'<table>','<table border="1" style="text-align:left;font-family: Calibri,Arial,Helvetica,sans-serif;border-collapse: collapse; border: 1px solid #f5f5f5;"')
											,'<th>','<th style="padding: 10px 20px;">')
											,'<td>','<td style="padding: 10px 20px;">')
											,'<thead><tr>','<tbody><tr style="background: #eb4737;color: #fff;">')
					SET @MarketingBody = REPLACE(@MarketingBody, '#SQLResultQuarter#',@TableStyle)
			--Select RSLstr1 FROM @RSLQtr
		----------------------------------------------------------------------------------------------------------------
		 
						--SELECT 'Start for Email Process'
        
						--Select * from FromEmailMaster
						--Select @SubjectLine, @MarketingBody

						SET @SubjectLine = @SubjectLine + ' - ' + Convert(varchar(12), @DTSubject, 106)
						DECLARE @ReturnID INT  = 0
						EXEC [dbo].[Beta_usp_IU_EmailNotificationToUser] 
							----@EmailTo	=  'jerry@rangam.com;kaitlyn@rangam.com;kevin@rangam.com',
							----@EmailBCC	= 'sandippatel@rangam.com',
							----@EmailCC	= 'nish@rangam.com;deepali@rangam.com;kedarhukeri@rangam.com',
							@EmailTo	    = @EmailTo  ,
							@EmailBCC	    = @EmailBCC, 
							@EmailCC	    = @EmailCC,
							@EmailSubject   = @SubjectLine,
							@EmailBody		= @MarketingBody,
							@FromEmailID	= 1,
							@SenderUserID	= 55,
							@CompanyID		= 1,
							@ID = @ReturnID

						--SELECT @SubjectLine as SubjectLine, @MarketingBody as MarketingBody



		END



	-----------------------------------------------------------------------------------------------------------------------------------
	-----------Candidate Profile list for Portal Updation.-----------------------------------------------------------------------------------
		IF (DATENAME(DW,Getdate()) ='Friday') OR (DATENAME(DW,Getdate()) ='Wednesday')
		BEGIN
			IF OBJECT_ID('Tempdb..#Portallist') IS NOT NULL 
			BEGIN
				DROP TABLE #Portallist;
			END

			SELECT ROW_NUMBER() OVER(ORDER BY CT.CandidateID) SrNo,
					CM.Firstname as [First Name], CM.LastName as [Last Name],
					ERM.EmailFrom AS [Email From]
					,ERM.EmailSubject AS [Email Subject],
					CT.CreatedDate AS [Profile Create Date]
				  INTO #Portallist
				FROM EmailReceiveFromSvcMaster ERM WITH (NOLOCK)
				INNER JOIN EmailReceiveFromSvcAttachment EA WITH (NOLOCK)
				  ON EA.EmailReceiveFromSvcID = ERM.EmailReceiveFromSvcID
				INNER JOIN CreatedProfilesTxn CT WITH (NOLOCK)
				  ON CT.EmailReceiveFromSVCAttachmentID = EA.EmailReceiveFromSVCAttachmentID
				INNER JOIN Candidatemaster CM WITH(NOLOCK) ON CM.candidateid  = CT.candidateid
				WHERE ERM.Emailto = 'createprofilesp@rangam.com'
				AND CT.CandidateID in (SELECT candidateid from candidateportal with(nolock) where PortalNameID = 38)
 

			IF Exists (select 1 from #Portallist)
			BEGIN
				SELECT *--@MarketingBody = TemplateFile, @SubjectLine =  TemplateTitle
						FROM TemplateMaster TM WITH (NOLOCK)
							WHERE TM.TemplateID = 133  


				SET @SQLQuery  = 'Select * from #Portallist'
				SELECT @headerlist = '', @columnslist = '', @DynTSQL = '';

			   SELECT  @headerlist += 'ISNULL (''' + NAME + ''',' + '''' + ' ' + '''' + ')' + ','
					 FROM 
					  sys.dm_exec_describe_first_result_set(@SQLQuery, NULL, 0)


			   SELECT @columnslist += 'ISNULL ([' + NAME + '],' + '''' + ' ' + '''' + ')' + ','
			   FROM sys.dm_exec_describe_first_result_set(@SQLQuery, NULL, 0)

			   SET @columnslist = left (@columnslist, Len (@columnslist) - 1) 
			   SET @headerlist = LEFT(@headerlist, LEN (@headerlist) - 1) -- trim the last comma from the list
			   SET @FROMPOS = CHARINDEX ('FROM', @SQLQuery, 1)
			   SET @restOfQuery = SUBSTRING(@SQLQuery, @FROMPOS, LEN(@SQLQuery) - @FROMPOS + 1)
			   SET @columnslist = Replace (@columnslist, '),', ') as TD,')
			   SET @headerlist = Replace (@headerlist, '),', ') as th,')
			   SET @headerlist += ' as th'
			   SET @columnslist += ' as TD'
			   SET @DynTSQL = CONCAT (
					 'SELECT CONVERT(NVARCHAR(MAX), (SELECT   
					  (SELECT ' 
					   ,@headerlist
					   , ' '
					   ,' FOR XML RAW(''tr''), ELEMENTS, TYPE) AS ''thead'','
					   ,' ( SELECT '
					   ,  @columnslist
						 ,' '
						 ,@restOfQuery
						,' FOR XML RAW (''tr''), ELEMENTS, TYPE) AS ''tbody''',
						' FOR XML PATH (''''), ROOT (''table'')))'
					   )

			
			   -------Select @DynTSQL
			   DECLARE @Portaldt TABLE(RSLstr1 Varchar(8000))
			
			   INSERT INTO @Portaldt(RSLstr1)
			   EXEC (@DynTSQL)


		  				SET @TableStyle = REPLACE(REPLACE(REPLACE(REPLACE(ISNULL((Select RSLstr1 FROM @Portaldt),''),'<table>','<table border="1" style="text-align:left;font-family: Calibri,Arial,Helvetica,sans-serif;border-collapse: collapse; border: 1px solid #f5f5f5;"')
												,'<th>','<th style="padding: 10px 20px;">')
												,'<td>','<td style="padding: 10px 20px;">')
												,'<thead><tr>','<tbody><tr style="background: #eb4737;color: #fff;">')
						SET @MarketingBody = REPLACE(@MarketingBody, '#SQLResult#',@TableStyle)
				--Select RSLstr1 FROM @RSLQtr
			----------------------------------------------------------------------------------------------------------------
		 
							--SELECT 'Start for Email Process'
        
							--Select * from FromEmailMaster
							--Select @SubjectLine, @MarketingBody

							SET @SubjectLine = @SubjectLine 
							DECLARE @ReturnID1 INT  = 0
							EXEC [dbo].[Beta_usp_IU_EmailNotificationToUser] 
								----@EmailTo	= 'karl@rangam.com',
								----@EmailBCC	= 'sandippatel@rangam.com',
								----@EmailCC	= 'deepali@rangam.com;kedarhukeri@rangam.com',
								@EmailTo	= @BulkImportEmailTo ,
								@EmailBCC	= @EmailBCC, 
								@EmailCC	= NULL,
								@EmailSubject   = @SubjectLine,
								@EmailBody		= @MarketingBody,
								@FromEmailID	= 1,
								@SenderUserID	= 55,
								@CompanyID		= 1,
								@ID = @ReturnID1

							--SELECT @SubjectLine as SubjectLine, @MarketingBody as MarketingBody
					IF OBJECT_ID('Tempdb..#Portallist') IS NOT NULL 
							BEGIN
								DROP TABLE #Portallist;
							END	
			END
			ELSE
			BEGIN
					 
							DECLARE @ReturnID2 INT  = 0
							EXEC [dbo].[Beta_usp_IU_EmailNotificationToUser] 
								----@EmailTo	= 'karl@rangam.com',
								----@EmailBCC	= 'sandippatel@rangam.com',
								----@EmailCC	= 'deepali@rangam.com;kedarhukeri@rangam.com',
								@EmailTo	= @BulkImportEmailTo  ,
								@EmailBCC	= @EmailBCC, 
								@EmailCC	= NULL,
								@EmailSubject   = 'Bulk import Candidate Profiles',
								@EmailBody		= 'All the candidate profiles have been mapped to their existing portal sources and the data is up to date.',
								@FromEmailID	= 1,
								@SenderUserID	= 55,
								@CompanyID		= 1,
								@ID = @ReturnID2
			END
		END



		
		IF OBJECT_ID('Tempdb..#ReqAction1') IS NOT NULL 
		BEGIN
			DROP TABLE #ReqAction1;
		END
		IF OBJECT_ID('Tempdb..#ReqsQuarter') IS NOT NULL 
		BEGIN
			DROP TABLE #ReqsQuarter;
		END;
		IF OBJECT_ID('Tempdb..#ReqAction') IS NOT NULL 
		BEGIN
			DROP TABLE #ReqAction;
		END
		IF OBJECT_ID('Tempdb..#Reqs') IS NOT NULL 
		BEGIN
			DROP TABLE #Reqs;
		END;

	SET NOCOUNT OFF;
	END TRY
BEGIN CATCH
	EXEC uspErrorHandling
	 
END CATCH;
END;

GO

