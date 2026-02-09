CREATE PROCEDURE [dbo].[Beta_Usp_Job_PowerAuto_SubmissionWithinHrs]
-- =============================================
-- Author :Sandip Patel
-- Create date : 22Nov2023
-- Description : Fetch Submission Within Hrs summary
-- EXEC [dbo].[Beta_Usp_Job_PowerAuto_SubmissionWithinHrs] 1
--==============================================
--Change history 
--Sr no       Name               date              Changes                                  Reason 
 --==============================================
--DECLARE
  @CompanyID INT = 1
AS
BEGIN
	BEGIN TRY
	 
	DECLARE
		 @StartDate datetime	=  CAST(DATEADD(dd, -1, GETDATE()) as DATE) 
		, @EndDate datetime		=   GETDATE() 
		 

		DELETE FROM dbo.ZeroSubmissionWithin4Hrs WITH (ROWLOCK, READPAST)
		WHERE CreatedDate < CAST(CAST(GETDATE() - 7 AS DATE) AS DATETIME)  ;

		WAITFOR DELAY '00:00:00.050';

		If OBJECT_ID('tempdb..#RequirementDetail') IS NOT NULL
		BEGIN
			DROP TABLE #RequirementDetail;
		END
		If OBJECT_ID('tempdb..#Submission') IS NOT NULL
		BEGIN
			DROP TABLE #Submission;
		END
	 

		SELECT AccountManager = UAM.DisplayUserName, SDM = USDM.DisplayUserName,  
				RM.RequirementID, 
				ISNULL(RD.CreatedDate,RM.CreatedDate) as CreatedDate,
				RAssign.RequirementAssignDate,
				 
				Rec.UserID RecruiterID, Rec.DisplayUserName RecruiterName
				INTO dbo.#RequirementDetail
				FROM  DBO.RequirementMaster RM WITH (NOLOCK)  
						INNER JOIN RequirementDates RD WITH (NOLOCK) ON RD.RequirementID = RM.RequirementID
						LEFT JOIN RequirementUserTxn rmTxn WITH (NOLOCK) ON rmTxn.RequirementID = RM.RequirementID
						LEFT OUTER JOIN UserMaster UAM WITH (NOLOCK) ON UAM.UserID = rmTxn.AccountManager
						LEFT OUTER JOIN UserMaster UTL WITH (NOLOCK) ON UTL.UserID = rmTxn.TeamLead
						LEFT OUTER JOIN UserMaster USDM WITH (NOLOCK) ON USDM.UserID = rmTxn.SDMID
						LEFT OUTER JOIN RequirementAssignTxn RAssign WITH (NOLOCK) ON RAssign.RequirementID = RM.RequirementID
						LEFT OUTER JOIN UserMaster Rec WITH (NOLOCK) ON Rec.UserID = RAssign.UserID 
						LEFT OUTER JOIN RequirementStatusTxn RST WITH (NOLOCK) ON RST.RequirementID = RM.RequirementID
						LEFT OUTER JOIN StatusMaster SM WITH (NOLOCK) ON SM.StatusID = RST.StatusID
						 
					WHERE  
						CAST(ISNULL(RD.CreatedDate, RM.CreatedDate) as date)  between CAST(@Startdate as DATE) and CAST(@EndDate as DATE)
				 		 AND RM.ClientID <> 110
							 AND SM.StatusID = 1
							 AND RM.CompanyID = @CompanyID
							 AND RAssign.RequirementAssignDate IS NOT NULL
							 AND NOT EXISTS(Select 1 from ZeroSubmissionWithin4Hrs z WiTH (NOLOCK) Where z.RequirementID = RM.RequirementID
										AND Rec.UserID = z.RecruiterID)

						-- AND RM.RequirementID = 130067	
	
			 --Select * from #RequirementDetail
								
			;WITH SubList as(		 
			SELECT  ROW_NUMBER() OVER(Partition by Ms.RequirementID Order by MS.ActionTakenDate asc ) SrNo,
				MS.RequirementID, MS.MultipleSelectionID,  
				MS.ActionTakenDate ,
				RecentOpenDate = (Select top 1 RSC.CreatedDate from RequirementStatusCommentTxn RSC WITH(NOLOCK)
							where RSC.RequirementID =  MS.RequirementID and RSC.StatusID in (1,11)  
							and MS.ActionTakenDate < RSC.CreatedDate
							order by RSC.StatusID desc, RSC.CreatedDate DESC )
				,ms.ActionTakenByUserID
				FROM VW_Submission MS WITH (NOLOCK)
				INNER JOIN #RequirementDetail RM WITH(NOLOCK) ON RM.RequirementID = MS.RequirementID
					
			WHERE Ms.CompanyID = @CompanyID
				AND MS.ActionTaken=3 		
				AND MS.ActionID >= 3 
				AND SubmissionStatus = 2
				--AND MS.RequirementID = 130067	
				
				)
				Select RequirementID, MultipleSelectionID, ActionTakenDate, RecentOpenDate , ActionTakenByUserID as SubmittionUserID
					INTO #Submission 
				FROM SubList Where Srno = 1 


			-- Select * from #Submission
			 --Select top 10 * from EmailToCandidate Order by 1 desc


		
		;WITH ReqAssing as (
		Select t.AccountManager  , t. SDM ,  t.RecruiterID,
				RecruiterName, UAM.UserEmail, T.RequirementID , RM.RequirementCode,
			 
				CASE WHEN T.RequirementID is null then 0 else 1 end as RequirementAssigned,
				Case When Exists(select 1 from #Submission tsb Where tsb.RequirementID = t.RequirementID)
					THEN 1 else 0 end Answered, 
					t.CreatedDate, t.RequirementAssignDate,
					sub.ActionTakenDate, 
				----datediff(hh, t.CreatedDate, ISNULL(sub.ActionTakenDate, t.CreatedDate)) as SubmittedtimeToCreated, 
				Case When NOT Exists(select 1 from #Submission tsb Where tsb.RequirementID = t.RequirementID 
							and tsb.SubmittionUserID = t.RecruiterID )
							AND datediff(MINUTE, t.RequirementAssignDate, GETDATE()) >= (60*4)
					THEN 1 
					else  0 end as [ZeroSubmissionWithin4Hours] 
				,CL.ClientName
			--,Case When Exists(select 1 from #Submission tsb Where tsb.RequirementID = t.RequirementID 
			--				and tsb.SubmittionUserID = t.RecruiterID )
			--	THEN datediff(MINUTE, t.RequirementAssignDate, sub.ActionTakenDate) 
			-- END AS TimeToTakenForSub
		from dbo.#RequirementDetail T WITH (NOLOCK)
		INNER JOIN DBO.RequirementMaster RM WITH (NOLOCK) on T.RequirementID = RM.RequirementID 
		INNER JOIN DBO.RequirementDates RD WITH (NOLOCK) ON RD.RequirementID = RM.RequirementID
		LEFT JOIN DBO.UserMaster UAM WITH (NOLOCK) ON UAM.UserID = T.RecruiterID
		LEFT JOIN DBO.ClientMaster CL WITH (NOLOCK) ON RM.ClientID = CL.ClientID
		LEFT JOIN #Submission as sub WITH (NOLOCK) on sub.RequirementID = t.RequirementID and sub.SubmittionUserID = t.RecruiterID
		WHERE 
			 
		  NOT EXISTS(Select 1 from ZeroSubmissionWithin4Hrs z WiTH (NOLOCK) Where z.RequirementID = t.RequirementID
										AND t.RecruiterID = z.RecruiterID)   

		)
		INSERT INTO ZeroSubmissionWithin4Hrs(AccountManager,SDM,RecruiterID,RecruiterName,UserEmail,RequirementID,RequirementCode
				,RequirementAssigned,Answered,CreatedDate,RequirementAssignDate,ActionTakenDate,ZeroSubmissionWithin4Hours,ClientName )
		SELECT AccountManager,SDM,RecruiterID,RecruiterName,UserEmail,RequirementID,RequirementCode
				,RequirementAssigned,Answered,CreatedDate,RequirementAssignDate,ActionTakenDate,ZeroSubmissionWithin4Hours,ClientName  
		from ReqAssing
		Where [ZeroSubmissionWithin4Hours] = 1
 


			
		If OBJECT_ID('tempdb..#RequirementDetail') IS NOT NULL
		BEGIN
			DROP TABLE #RequirementDetail;
		END
		If OBJECT_ID('tempdb..#Submission') IS NOT NULL
		BEGIN
			DROP TABLE #Submission;
		END
	END TRY
	BEGIN CATCH 
    EXEC uspErrorHandling
	END CATCH
END

GO

