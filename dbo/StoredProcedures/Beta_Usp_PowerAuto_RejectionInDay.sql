CREATE PROCEDURE [dbo].[Beta_Usp_PowerAuto_RejectionInDay]
-- =============================================
-- Author		: Sandip Patel
-- Create date	: 11/10/2023
--			EXEC [dbo].[Beta_Usp_PowerAuto_RejectionInDay] @CompanyID =1, @SelectionID = 5944520
-- =============================================			
 @SelectionID INT  = 0 ,
 @CompanyID INT = 1
AS
     BEGIN
         BEGIN TRY
             SET NOCOUNT ON;
			 

			 Select RM.RequirementID, RM.RequirementCode  
						,clm.ClientName, JTM.JobTitleText, CAST( MS.ActionTakenDate As date) AS ActionTakenDate
						,MS.ActionTaken as ActionName 
						,CONCAT (Cm.FirstName,' ',Cm.LastName ) AS CandidateName , CM.CandidateID,
						UM.DisplayUserName as ServiceDeliveryManager,
						AMuser.DisplayUserName as AccountManager,
						S.SelectionID,
						RM.CreatedDate RequirementCreatedDate,
						Sub.ActionTakenDate as SubmissionDate,
						 subusr.UserEmail
						 from VW_Submission Sub  WITH(NOLOCK)  
						INNER JOIN MultipleSelection MS WITH(NOLOCK) ON Sub.MultipleSelectionID = MS.MultipleSelectionID   
						INNER JOIN Selection S WITH(NOLOCK) ON MS.SelectionID = S.SelectionID
						INNER JOIN SingleSelection Ss WITH(NOLOCK) ON ss.SelectionID = S.SelectionID
						INNER Join CandidateMaster Cm WITH(NOLOCK) ON S.CandidateID=CM.CandidateID
						INNER JOIN RequirementMaster RM WITH(NOLOCK) ON s.RequirementID =RM.RequirementID
						LEFT JOIN RequirementUserTXN RUT WITH(NOLOCK) ON RUT.RequirementID=RM.RequirementID
						LEFT JOIN USERMAster UM WITH(NOLOCK) ON UM.USERID = RUT.SDMID
						LEFT JOIN USERMAster AMuser WITH(NOLOCK) ON AMuser.USERID = RUT.AccountManager
						LEFT JOIN USERMAster subUsr WITH(NOLOCK) ON subUsr.USERID = sub.ActionTakenByUserID 
						LEFT JOIN ClientMaster CLM WITH(NOLOCK) ON CLM.ClientID = RM.ClientID
						LEFT JOIN JobTitleMaster JTM WITH(NOLOCK) ON RM.JobTitleID = JTM.JobTitleID
					Where  MS.ActionTaken = 3 		
										AND SS.ActionID >= 3 AND @SelectionID = S.SelectionID
										AND RM.CompanyID = @CompanyID
										 


			 --;WITH SubRecs as (
				--	Select RM.RequirementID, RM.RequirementCode  , RJM.ReasonID
				--		,clm.ClientName, JTM.JobTitleText, CAST( MS.ActionTakenDate As date) AS ActionTakenDate
				--		,AM.ActionName 
				--		,CONCAT (Cm.FirstName,' ',Cm.LastName ) AS CandidateName , CM.CandidateID,
				--		UM.DisplayUserName as ServiceDeliveryManager,
				--		AMuser.DisplayUserName as AccountManager,
				--		S.SelectionID,
				--		x.RMCreatedDate RequirementCreatedDate,
				--		x.SBActionTakenDate as SubmissionDate,
				--		x.SubmissionTime,
				--		sl.ActionTakenDate as ShortlistedDate,
				--		x.StatusName,
				--		RJM.RejectedComment
				--		 from RejectedMaster RJM WITH(NOLOCK)
				--		 LEFT JOIN  ReasonForStagesMaster SFSM WITH(NOLOCK)    ON RJM.ReasonID = SFSM.ReasonID
				--		LEFT JOIN MultipleSelection MS WITH(NOLOCK) ON MS.MultipleSelectionID = RJM.MultipleSelectionID
				--		LEFT JOIN Selection S WITH(NOLOCK) ON MS.SelectionID = S.SelectionID
				--		LEFT JOIN SingleSelection Ss WITH(NOLOCK) ON ss.SelectionID = S.SelectionID
				--		Inner Join CandidateMaster Cm WITH(NOLOCK) ON S.CandidateID=CM.CandidateID
				--		LEFT JOIN RequirementMaster RM WITH(NOLOCK) ON s.RequirementID =RM.RequirementID
				--		LEFT JOIN RequirementUserTXN RUT WITH(NOLOCK) ON RUT.RequirementID=RM.RequirementID
				--		LEFT JOIN USERMAster UM WITH(NOLOCK) ON UM.USERID=RUT.SDMID
				--		LEFT JOIN USERMAster AMuser WITH(NOLOCK) ON AMuser.USERID=RUT.AccountManager
				--		LEFT JOIN ClientMaster CLM WITH(NOLOCK) ON CLM.ClientID = RM.ClientID
				--		LEFT JOIN JobTitleMaster JTM WITH(NOLOCK) ON RM.JobTitleID = JTM.JobTitleID
				--		Inner JOIn ActionMaster AM WITH(NOLOCK) ON AM.ActionID=RejectedFromAction
				--		LEFT JOIN (SELECT ISNULL(RD1.CreatedDate,RM1.CreatedDate) RMCreatedDate, MS1.ActionTakenDate SBActionTakenDate, 
				--						datediff(hh, ISNULL(RD1.CreatedDate,RM1.CreatedDate), MS1.ActionTakenDate) SubmissionTime,
				--						RM1.RequirementID,s1.CandidateID,S1.SelectionID	, SM11.StatusName			
				--				 FROM MultipleSelection MS1	 WITH (NOLOCK)
				--						INNER JOIN SubmissionTXN ST1 WITH (NOLOCK) ON ST1.MultipleSelectionID = MS1.MultipleSelectionID
				--						INNER JOIN SubmissionMaster SM1 WITH (NOLOCK) ON SM1.SubmissionID = ST1.SubmissionID 
				--						INNER JOIN Selection S1 WITH (NOLOCK) ON S1.SelectionID = MS1.SelectionID
				--						INNER JOIN SingleSelection SS1 WITH (NOLOCK) ON SS1.SelectionID = MS1.SelectionID
				--						INNER JOIN RequirementMaster RM1 WITH(NOLOCK) ON rm1.RequirementID=s1.RequirementID
				--						INNER JOIN RequirementDates RD1 WITH (NOLOCK) ON RD1.RequirementID = RM1.RequirementID
				--						INNER JOIN ClientMaster CM1 WITH(NOLOCK) ON cm1.ClientID = RM1.ClientID
				--						INNER JOIN MultipleSelection Assesment1 WITH(NOLOCK) ON S1.SelectionID=Assesment1.SelectionID and Assesment1.ActionTaken = 1
				--						LEFT JOIN RequirementStatusTxn RST1 WITH (NOLOCK) ON RST1.RequirementID = RM1.RequirementID
				--						LEFT JOIN StatusMaster SM11 WITH (NOLOCK) ON SM11.StatusID = RST1.StatusID
				--					WHERE Ms1.CompanyID = 1 
				--						AND MS1.ActionTaken = 3 		
				--						AND SS1.ActionID >= 3 
				--						AND SubmissionStatus = 2
				--						AND RM1.ClientID <> 110
				--						) X on S.RequirementID = x.RequirementID and S.CandidateID = x.CandidateID
				--						AND S.SelectionID = x.SelectionID
				--		LEFT JOIN VW_Shortlist sl WITH(NOLOCK) ON sl.CandidateId = s.CandidateID and sl.RequirementID = s.RequirementID and sl.SelectionID = s.SelectionID 				 
				--	Where Ms.ActionTaken = 9
				--	AND SS.ActionID = 9
				--	AND CAST(MS.ActionTakenDate as date) >= CAST('2025-01-01' as date) --CAST(GETDATE() as date))
				--	AND @SelectionID = S.SelectionID
				--	)
				--	Select -- SubRecs.CandidateID, SubRecs.SelectionID, 
						 
				--		ClientName ,  
				--		AccountManager,
				--		ServiceDeliveryManager   ,
				--		SubRecs.ActionTakenDate as RejectionDate,
				--		SFSM.ReasonText, 
				--		ActionName AS RejectedFromActionText , 
				--		SubRecs.RequirementID,
				--		SubRecs.RequirementCode, 
				--		RequirementCreatedDate,
				--		StatusName , 
				--		JobTitleText, 
				--		CandidateName,
				--		SubmissionDate,
				--		SubmissionTime,
				--		ShortlistedDate,
				--		RejectedComment
				--	FROM SubRecs LEFT JOIN ReasonForStagesMaster SFSM WITH(NOLOCK) 
				--	  On SubRecs.ReasonID= SFSM.ReasonID
				--	 Order by SubRecs.ActionTakenDate desc

			 --SELECT 1 as Success

         END TRY
         BEGIN CATCH
             EXEC dbo.Usperrorhandling;
         END CATCH;
     END;

GO

