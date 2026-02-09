CREATE PROCEDURE [dbo].[Beta_Usp_Service_SubmissionWithinHrs]
-- =============================================
-- Author :Sandip Patel
-- Create date : 22Nov2023
-- Description : Fetch Submission Within Hrs summary
-- EXEC [dbo].[Beta_Usp_Service_SubmissionWithinHrs] @StartDate = '2025-01-01', @EndDate = '2025-03-31'
--==============================================
--Change history 
--Sr no       Name               date              Changes                                  Reason 
--1      Sunil Jadhav       12 Dec 2024         Replaced Vw_hired with [VW_HiredList]    Performance tunning 
--2		 Sandip Patel		27 Jun 2025			Update SubmittedTime Login. New Logic Given by Rajan. 
--																	1 Req Start date should be consider when it become a open  / Re-open state.
--																	2 Hours calculate should be 8 hrs par day and excluded weekend days.
--==============================================
--DECLARE
 @StartDate datetime = NULL
, @EndDate datetime =NULL
AS
BEGIN
	BEGIN TRY
	
		--DECLARE @StartDate Datetime = null, @EndDate Datetime = null, @DT Datetime   =  getdate();

		--SELECT @StartDate = DATEADD(DAY,-7,DATEADD(DAY, 2 - DATEPART(WEEKDAY, @DT), CAST(@DT AS DATE))) ,
		--	   @EndDate = DATEADD(DAY,-7,DATEADD(DAY, 8 - DATEPART(WEEKDAY, @DT), CAST(@DT AS DATE)))

		------For testing on DEV and Staging
		--SELECT @StartDate = DATEADD(YEAR,-7,DATEADD(DAY, 2 - DATEPART(WEEKDAY, @DT), CAST(@DT AS DATE))) ,
		--		@EndDate = DATEADD(DAY,-7,DATEADD(DAY, 8 - DATEPART(WEEKDAY, @DT), CAST(@DT AS DATE)))



		If OBJECT_ID('tempdb..#RequirementDetail') IS NOT NULL
		BEGIN
			DROP TABLE #RequirementDetail;
		END
		If OBJECT_ID('tempdb..#Submission') IS NOT NULL
		BEGIN
			DROP TABLE #Submission;
		END
		If OBJECT_ID('tempdb..#OverAllSubmission') IS NOT NULL
		BEGIN
			DROP TABLE #OverAllSubmission;
		END
		If OBJECT_ID('tempdb..#Summ') IS NOT NULL
		BEGIN
			DROP TABLE #Summ;
		END

		SELECT AccountManager = UAM.DisplayUserName, SDM = USDM.DisplayUserName, cm.ClientID, ClientName,   RM.RequirementID, PositionsOpened,
				StatusName, ISNULL(RD.CreatedDate,RM.CreatedDate) as CreatedDate, CAT.CategoryName as Category ,msp.MSPName as MSP, 
				Club.Clubname as Club, cnt.CountryName
				INTO dbo.#RequirementDetail
				FROM  DBO.RequirementMaster RM WITH (NOLOCK)  
						INNER JOIN RequirementDates RD WITH (NOLOCK) ON RD.RequirementID = RM.RequirementID
						LEFT JOIN RequirementUserTxn rmTxn WITH (NOLOCK) ON rmTxn.RequirementID = RM.RequirementID
						LEFT OUTER JOIN UserMaster UAM WITH (NOLOCK) ON UAM.UserID = rmTxn.AccountManager
						LEFT OUTER JOIN UserMaster UTL WITH (NOLOCK) ON UTL.UserID = rmTxn.TeamLead
						LEFT OUTER JOIN UserMaster USDM WITH (NOLOCK) ON USDM.UserID = rmTxn.SDMID
						LEFT OUTER JOIN RequirementStatusTxn RST WITH (NOLOCK) ON RST.RequirementID = RM.RequirementID
						LEFT OUTER JOIN StatusMaster SM WITH (NOLOCK) ON SM.StatusID = RST.StatusID
						LEFT OUTER JOIN ClientMaster CM WITH (NOLOCK) ON CM.ClientID = RM.ClientID
						LEFT OUTER JOIN MSPMaster msp With(NOLOCK) on msp.MSPMasterid = cm.MSPMasterid 
						LEFT OUTER JOIN CategoryMaster CAT With(NOLOCK) on CAT.CategoryId = RM.CategoryId
						LEFT OUTER JOIN ClubMaster Club With(NOLOCK) on CAT.Clubid = Club.Clubid
						LEFT OUTER JOIN CountryMaster cnt With(NOLOCK) on cnt.Countryid = rm.Countryid
					WHERE  CAST(ISNULL(RD.CreatedDate, RM.CreatedDate) as date)  between CAST(@Startdate as DATE) and CAST(@EndDate as DATE)
				 			 AND RM.ClientID <> 110
							 and SM.StatusID not in (5,7,8,10,12,13)

		SELECT S.SelectionID, CM.ClientID, 
				S.RequirementID,  s.CandidateID,
				ISNULL(RD.CreatedDate,RM.CreatedDate) as CreatedDate,
				MS.ActionTakenDate, 
				---SubmittedTime = datediff(hh, RM.CreatedDate, MS.ActionTakenDate), sm1.StatusName
				SubmittedTime = dbo.[udf_GetActualWorkingMinsBetweenDateRange](
					ISNULL((Select top 1 RSC.CreatedDate from RequirementStatusCommentTxn RSC WITH(NOLOCK)
							where RSC.RequirementID =  s.RequirementID and RSC.StatusID in (1,11) and MS.ActionTakenDate > RSC.CreatedDate 
							order by RSC.StatusID desc, RSC.CreatedDate DESC ),RM.CreatedDate), 
								MS.ActionTakenDate)  

				INTO #Submission 
			 FROM MultipleSelection MS WITH (NOLOCK)
				INNER JOIN SubmissionTXN ST WITH (NOLOCK) ON ST.MultipleSelectionID = MS.MultipleSelectionID
				INNER JOIN SubmissionMaster SM WITH (NOLOCK) ON SM.SubmissionID = ST.SubmissionID 
				INNER JOIN Selection S WITH (NOLOCK) ON S.SelectionID = MS.SelectionID
				INNER JOIN SingleSelection SS WITH (NOLOCK) ON SS.SelectionID = MS.SelectionID
				INNER JOIN RequirementMaster RM WITH(NOLOCK) ON rm.RequirementID=s.RequirementID
				INNER JOIN RequirementDates RD WITH (NOLOCK) ON RD.RequirementID = RM.RequirementID
				INNER JOIN ClientMaster CM WITH(NOLOCK) ON cm.ClientID = RM.ClientID
				INNER JOIN MultipleSelection Assesment WITH(NOLOCK) ON S.SelectionID=Assesment.SelectionID and Assesment.ActionTaken = 1
				LEFT OUTER JOIN RequirementStatusTxn RST WITH (NOLOCK) ON RST.RequirementID = RM.RequirementID
				LEFT OUTER JOIN StatusMaster SM1 WITH (NOLOCK) ON SM1.StatusID = RST.StatusID
			WHERE Ms.CompanyID = 1 
				AND MS.ActionTaken=3 		
				AND SS.ActionID >= 3 
				AND SubmissionStatus = 2
				AND ISNULL(RD.CreatedDate,RM.CreatedDate) between CAST(@Startdate as DATE) and CAST(@EndDate as DATE)
				AND RM.ClientID <> 110
				AND SM1.StatusID not in (5,7,8,10,12,13)

		SELECT S.SelectionID, CM.ClientID, 
				S.RequirementID,  s.CandidateID,
				ISNULL(RD.CreatedDate,RM.CreatedDate) as CreatedDate,
				MS.ActionTakenDate, 
				---SubmittedTime = datediff(hh, RM.CreatedDate, MS.ActionTakenDate), sm1.StatusName
				SubmittedTime = dbo.[udf_GetActualWorkingMinsBetweenDateRange](
					ISNULL((Select top 1 RSC.CreatedDate from RequirementStatusCommentTxn RSC WITH(NOLOCK)
							where RSC.RequirementID =  s.RequirementID and RSC.StatusID in (1,11) and MS.ActionTakenDate > RSC.CreatedDate 
							order by RSC.StatusID desc, RSC.CreatedDate DESC ),RM.CreatedDate), 
								MS.ActionTakenDate) 

				INTO #OverAllSubmission 
			 FROM MultipleSelection MS WITH (NOLOCK)
				INNER JOIN SubmissionTXN ST WITH (NOLOCK) ON ST.MultipleSelectionID = MS.MultipleSelectionID
				INNER JOIN SubmissionMaster SM WITH (NOLOCK) ON SM.SubmissionID = ST.SubmissionID 
				INNER JOIN Selection S WITH (NOLOCK) ON S.SelectionID = MS.SelectionID
				INNER JOIN SingleSelection SS WITH (NOLOCK) ON SS.SelectionID = MS.SelectionID
				INNER JOIN RequirementMaster RM WITH(NOLOCK) ON rm.RequirementID=s.RequirementID
				INNER JOIN RequirementDates RD WITH (NOLOCK) ON RD.RequirementID = RM.RequirementID
				INNER JOIN ClientMaster CM WITH(NOLOCK) ON cm.ClientID = RM.ClientID
				INNER JOIN MultipleSelection Assesment WITH(NOLOCK) ON S.SelectionID=Assesment.SelectionID and Assesment.ActionTaken = 1
				LEFT OUTER JOIN RequirementStatusTxn RST WITH (NOLOCK) ON RST.RequirementID = RM.RequirementID
				LEFT OUTER JOIN StatusMaster SM1 WITH (NOLOCK) ON SM1.StatusID = RST.StatusID
			WHERE Ms.CompanyID = 1 
				AND MS.ActionTaken=3 		
				AND SS.ActionID >= 3 
				AND SubmissionStatus = 2
				AND cast(ms.ActionTakenDate as date)  between CAST(@Startdate as DATE) and CAST(@EndDate as DATE)
				AND RM.ClientID <> 110
				AND SM1.StatusID not in (5,7,8,10,12,13)

		DECLARE @4Hrs int = (4*60), @8Hrs int  = (8*60), @24Hrs INT  = (24*60), @48Hrs INT = (48*60), @72Hrs INT  = (72*60), @120Hrs INT  = (120*60)

		Select  VS.RequirementID, vs.ClientID, vs.SelectionID,  vs.CandidateID, 
					[Sub(0-4 hrs)]		= SUM(Case when VS.SubmittedTime <=@4Hrs Then 1 ELSE 0 END) ,
						[Sub(4-8 hrs)]		= SUM(Case when VS.SubmittedTime >@4Hrs and  VS.SubmittedTime <= @8Hrs Then 1 ELSE 0 END ),
						[Sub(8-24 hrs)]		= SUM(Case when VS.SubmittedTime >@8Hrs and  VS.SubmittedTime <= @24Hrs Then 1 ELSE 0 END ),
						[Sub(24-48 hrs)]	= SUM(Case when VS.SubmittedTime >@24Hrs and  VS.SubmittedTime <= @48Hrs Then 1 ELSE 0 END ),
						[Sub(48-72 hrs)]	= SUM(Case when VS.SubmittedTime >@48Hrs and  VS.SubmittedTime <= @72Hrs Then 1 ELSE 0 END ),
						[Sub(72-120 hrs)]	= SUM(Case when VS.SubmittedTime >@72Hrs and  VS.SubmittedTime <= @120Hrs Then 1 ELSE 0 END ),
						[Sub(120+ hrs)]		= SUM(Case when VS.SubmittedTime >@120Hrs  Then 1 ELSE 0 END ) , 
						[Hired(0-4 hrs)]	= SUM(Case when VS.SubmittedTime <= @4Hrs and VH.CandidateId is not null Then 1 ELSE 0 END ),
						[Hired(4-8 hrs)]	= SUM(Case when VS.SubmittedTime >@4Hrs	and   VS.SubmittedTime <= @8Hrs  and VH.CandidateId is not null Then 1 ELSE 0 END ),
						[Hired(8-24 hrs)]	= SUM(Case when VS.SubmittedTime >@8Hrs and   VS.SubmittedTime <= @24Hrs and VH.CandidateId is not null Then 1 ELSE 0 END ),
						[Hired(24-48 hrs)]	= SUM(Case when VS.SubmittedTime >@24Hrs and  VS.SubmittedTime <= @48Hrs and VH.CandidateId is not null Then 1 ELSE 0 END ),
						[Hired(48-72 hrs)]	= SUM(Case when VS.SubmittedTime >@48Hrs and  VS.SubmittedTime <= @72Hrs and VH.CandidateId is not null Then 1 ELSE 0 END ),
						[Hired(72-120 hrs)] = SUM(Case when VS.SubmittedTime >@72Hrs and  VS.SubmittedTime <= @120Hrs and VH.CandidateId is not null Then 1 ELSE 0 END ),
						[Hired(120+ hrs)]	= SUM(Case when VS.SubmittedTime >@120Hrs and VH.CandidateId is not null Then 1 ELSE 0 END),
						[Hired] = sum(Case when VH.CandidateId is not null Then 1 ELSE 0 END)
						INTO #Summ
 					from #OverAllSubmission  VS WITH(NOLOCK) 
						LEFT JOIN  [VW_HiredList] VH WITH(NOLOCK) ON VH.RequirementID = VS.RequirementID
							and vs.SelectionID = vh.SelectionID 
							and vs.CandidateID = vh.CandidateId
					 --Where vs.Clientid  = 191
					GROUP BY VS.RequirementID ,  vs.ClientID, vs.SelectionID,  vs.CandidateID 

		Select AccountManager = UAM.DisplayUserName, SDM = USDM.DisplayUserName, CM.ClientID, cm.ClientName,   T.RequirementID, RM.PositionsOpened,
				SM.StatusName, ISNULL(RD.CreatedDate,RM.CreatedDate) as CreatedDate, CAT.CategoryName as Category ,msp.MSPName as MSP, 
				Club.Clubname as Club, cnt.CountryName,
				CASE WHEN T.RequirementID is null then 0 else 1 end as Req,
				Case When Exists(select 1 from #Submission tsb Where tsb.RequirementID = t.RequirementID
					AND CAST(tsb.ActionTakenDate as DATE) between CAST(@Startdate as DATE) and CAST(@EndDate as DATE))
					THEN 1 else 0 end Answered,
				Sub = (Select Count(1) 
							from #Submission vs  
					WHERE CAST(VS.ActionTakenDate as DATE) BETWEEN CAST(@Startdate as DATE) AND CAST(@EndDate as DATE)
							AND VS.RequirementID = T.RequirementID 
							AND VS.SelectionID = sub.SelectionID
							AND vs.CandidateID = sub.CandidateID),
				 ISNULL([Sub(0-4 hrs)]		,0) AS SubZeroToFourHrs	,	
				 ISNULL([Sub(4-8 hrs)]		,0) AS SubFourToEightHrs,	
				 ISNULL([Sub(8-24 hrs)]		,0) AS SubEightTo24Hrs	,	
				 ISNULL([Sub(24-48 hrs)]	,0) AS Sub24To48Hrs	,	
				 ISNULL([Sub(48-72 hrs)]	,0) AS Sub48To72Hrs	,	
				 ISNULL([Sub(72-120 hrs)]	,0) AS Sub72To120Hrs		,	
				 ISNULL([Sub(120+ hrs)]		,0) AS Sub120PlusHrs			,
				 ISNULL([Hired(0-4 hrs)]	,0) AS HiredZeroToFourHrs	,	
				 ISNULL([Hired(4-8 hrs)]	,0) AS HiredFourToEightHrs	,	
				 ISNULL([Hired(8-24 hrs)]	,0) AS HiredEightTo24Hrs	,	
				 ISNULL([Hired(24-48 hrs)]	,0) AS Hired24To48Hrs	,	
				 ISNULL([Hired(48-72 hrs)]	,0) AS Hired48To72Hrs		,	
				 ISNULL([Hired(72-120 hrs)]	,0) AS Hired72To120Hrs,	
				 ISNULL([Hired(120+ hrs)]	,0) AS Hired120PlusHrs	,
				 sub.Hired , Club.ClubName
				--Hired = (Select Count(1) from [VW_HiredList] VH WITH(NOLOCK) 
				--	WHERE CAST(VH.ActionTakenDate as DATE) between CAST(@Startdate as DATE) and CAST(@EndDate as DATE)
				--	and VH.RequirementID = T.RequirementID) 

		

		from dbo.#RequirementDetail T WITH(NOLOCK)
		INNER JOIN DBO.RequirementMaster RM WITH (NOLOCK) on T.RequirementID = RM.RequirementID 
						INNER JOIN RequirementDates RD WITH (NOLOCK) ON RD.RequirementID = RM.RequirementID
						LEFT JOIN RequirementUserTxn rmTxn WITH (NOLOCK) ON rmTxn.RequirementID = RM.RequirementID
						LEFT OUTER JOIN UserMaster UAM WITH (NOLOCK) ON UAM.UserID = rmTxn.AccountManager
						LEFT OUTER JOIN UserMaster UTL WITH (NOLOCK) ON UTL.UserID = rmTxn.TeamLead
						LEFT OUTER JOIN UserMaster USDM WITH (NOLOCK) ON USDM.UserID = rmTxn.SDMID
						LEFT OUTER JOIN RequirementStatusTxn RST WITH (NOLOCK) ON RST.RequirementID = RM.RequirementID
						LEFT OUTER JOIN StatusMaster SM WITH (NOLOCK) ON SM.StatusID = RST.StatusID
						LEFT OUTER JOIN ClientMaster CM WITH (NOLOCK) ON CM.ClientID = RM.ClientID
						LEFT OUTER JOIN MSPMaster msp With(NOLOCK) on msp.MSPMasterid = cm.MSPMasterid 
						LEFT OUTER JOIN CategoryMaster CAT With(NOLOCK) on CAT.CategoryId = RM.CategoryId
						LEFT OUTER JOIN ClubMaster Club With(NOLOCK) on CAT.Clubid = Club.Clubid
						LEFT OUTER JOIN CountryMaster cnt With(NOLOCK) on cnt.Countryid = rm.Countryid
		LEFT JOIN #Summ as sub WITH(NOLOCK) on sub.RequirementID = t.RequirementID 


	END TRY
	BEGIN CATCH 
    EXEC uspErrorHandling
	END CATCH
END

GO

