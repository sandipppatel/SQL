CREATE PROCEDURE [Beta_Usp_RTN_Career_RequirementListingByJobAlertID] 

/*
	Author		:	Apeksha Patel 
	Created date	:	13-May-2020
	Description	:	List Of open requirements to display in career.rangam.com by JobAlertMaster ID
 	Parameters	:	EXEC	 [dbo].[Beta_Usp_Career_RequirementListingByJobAlertID]

*/

--DECLARE 
@PageNo           INT = 1,
@PageSize         INT = 20,
@JobAlertMasterID INT = 0
AS
     BEGIN
         BEGIN TRY
             SET NOCOUNT ON;
             DECLARE @FirstRec INT, @SCNT INT= 1, @IsZipCode INT= 0, @CandidateID INT = 0;
             SELECT @FirstRec = (@PageNo - 1) * @PageSize;

             SELECT RM.RequirementID, ISNULL(CM.CandidateID ,0) as CandidateID  INTO #TempRequirementIDs
                    --RequirementJobDescription,
                    --REPLACE(RM.RequirementDuration, 'Perm', 'Permanent') AS RequirementDuration,
                    --JTM.JobTitleText,
                    --COALESCE(CM.CityName+', ', '')+COALESCE(SM.StateShortName+' ', '')+ISNULL(ZCM.ZIPCode, '') AS RequirementAddress,
                    --JT.JobTypeText,
                    --CONCAT(FORMAT(RD.CreatedDate, 'dd'), +' '+FORMAT(RD.CreatedDate, 'MMM')) AS PostedDate,
                    --COUNT(1) OVER() AS TotalCount,
                    --CM.CityName,
                    --SM.StateName
             FROM JobAlertTxn JAT WITH (NOLOCK)
                  INNER JOIN RequirementMaster RM WITH (NOLOCK) ON RM.RequirementID = JAT.RequirementID
			   INNER JOIN JobAlertMaster JAM WITH (NOLOCK) ON JAM.JobAlertMasterID = JAT.JobAlertMasterID
			   left Join CandidateMaster CM WITH(NOLOCK) ON CM.Email = JAM.Email
			   --INNER JOIN JobTitleMaster JTM WITH (NOLOCK) ON JTM.JobTitleID = RM.JobTitleID
                  --INNER JOIN JobTypeMaster JT WITH (NOLOCK) ON JT.JobTypeID = RM.JobTypeID
                  --LEFT JOIN RequirementDates RD WITH (NOLOCK) ON RD.RequirementID = RM.RequirementID
                  --LEFT OUTER JOIN RequirementLocation RL WITH (NOLOCK) ON RM.RequirementID = RL.RequirementID
                  --LEFT OUTER JOIN AddressMASter AM WITH (NOLOCK) ON RL.AddressID = AM.AddressID
                  --LEFT OUTER JOIN ZIPCodeMASter ZCM WITH (NOLOCK) ON AM.ZIPCodeID = ZCM.ZIPCodeID
                  --LEFT OUTER JOIN CityMASter CM WITH (NOLOCK) ON ZCM.CityID = CM.CityID
                  --LEFT OUTER JOIN StateMASter SM WITH (NOLOCK) ON CM.StateID = SM.StateID
             WHERE JAT.JobAlertMasterID = @JobAlertMasterID


             SELECT	RM.RequirementID
		,RM.RequirementCode
		,cm.CityName
		,sm.StateName
		,coalesce(CM.CityName+', ', '')+ coalesce(SM.StateShortName+' ', '') + isnull(ZCM.ZIPCode, '') AS RequirementAddress
		,JT.JobTitleText
		,RD.CreatedDate
		,RM.RequirementOpenDate
		,REPLACE(RM.RequirementDuration,'Perm','Permanent') as RequirementDuration
		,RR.BillRateFromClient 
		,RR.PayRateToCandidate
		,RM.RequirementCloseTentativeDate
		,RM.RequirementJobDescription
		,REPLACE(REPLACE(REPLACE(REPLACE([dbo].[udf_StripHTML](RM.RequirementJobDescription),'&amp;',''),'&nbsp;',''),'\r\n',''),'&rsquo;','''')  AS RequirementJobDescriptionText
		,S.SelectionID
		,COUNT(RM.RequirementID) Over() as TotalCount
		,ZCM.Latitude
		,ZCM.Longitude
		,IsApplyThroughRTN = (CASE WHEN EXISTS (Select 1 from CandidateRequirementActivityTxn CRA WITH(NOLOCK) Where CRA.Requirementid = RM.RequirementID and Candidateid = bsm.CandidateID and JobActivityTypeID = 1) THEN 1 ELSE 0 END)
		,IsSavedThroughRTN = (CASE WHEN EXISTS (Select 1 from CandidateRequirementActivityTxn CRA WITH(NOLOCK) Where CRA.Requirementid = RM.RequirementID and Candidateid = bsm.CandidateID and JobActivityTypeID = 2) THEN 1 ELSE 0 END)
		,IsSharedThroughRTN = (CASE WHEN EXISTS (Select 1 from CandidateRequirementActivityTxn CRA WITH(NOLOCK) Where CRA.Requirementid = RM.RequirementID and Candidateid = bsm.CandidateID and JobActivityTypeID = 3) THEN 1 ELSE 0 END)
		,IsViewedThroughRTN = (CASE WHEN EXISTS (Select 1 from CandidateRequirementActivityTxn CRA WITH(NOLOCK) Where CRA.Requirementid = RM.RequirementID and Candidateid = bsm.CandidateID and JobActivityTypeID = 4) THEN 1 ELSE 0 END)
		, CASE WHEN ACM.ActionID = 1 THEN 'Application Received'
							 WHEN ACM.ActionID = 2 THEN 'In Review'
							 WHEN ACM.ActionID = 3 THEN 'Submitted'
							 WHEN ACM.ActionID = 4 THEN 'Shortlisted'
							 WHEN ACM.ActionID = 5 THEN 'Interviewed'
							 WHEN ACM.ActionID = 6 THEN 'Offer Received' 
							 WHEN ACM.ActionID = 7 THEN 'Hired' 
								--CASE WHEN OAM.HiringStatusID = 1  THEN 'On Boarding'
								--  WHEN OAM.HiringStatusID = 2  THEN 'Hired' 
								--  WHEN OAM.HiringStatusID = 3  THEN 'Not Hired' 
								--  END
						  ELSE ''
							END	AS StatusName
		,CTM.CategoryName
		,(CASE WHEN DATEDIFF(MM,RM.CreatedDate,GETDATE()) > 12 THEN CONVERT(VARCHAR(20), RM.CreatedDate, 107) 
			  WHEN DATEDIFF(MM,RM.CreatedDate,GETDATE()) > 8 THEN '8 Months ago'
			  WHEN DATEDIFF(MM,RM.CreatedDate,GETDATE()) > 6 THEN '6 Months ago'
			  WHEN DATEDIFF(MM,RM.CreatedDate,GETDATE()) > 4 THEN '4 Months ago'
			  WHEN DATEDIFF(MM,RM.CreatedDate,GETDATE()) > 2 THEN '2 Months ago'
			  WHEN DATEDIFF(MM,RM.CreatedDate,GETDATE()) > 1 THEN '1 Month ago'
			  WHEN DATEDIFF(DD,RM.CreatedDate,GETDATE()) > 15 THEN '15 Days ago'
			  WHEN DATEDIFF(DD,RM.CreatedDate,GETDATE()) > 7 THEN '7 Days ago'
			  WHEN DATEDIFF(DD,RM.CreatedDate,GETDATE()) > 1 THEN '1 Day ago'
			  WHEN DATEDIFF(DD,RM.CreatedDate,GETDATE()) <= 1 THEN 'Today'
			END 	 )  AS JobPostDuration
			,UM.DisplayUserName
			,UM.UserEmail
			,CASE WHEN ISNULL(UM.CellPhone, UM.WorkPhone) is null then '908-704-8843 ✖ '+ LTRIM(STR(UM.Extension))
			 ELSE ISNULL(UM.CellPhone, UM.WorkPhone) END  Mobile 
			--,(Select [URLName]  from [dbo].[WebsiteURL] where [URLID] = 3) + LTRIM(STR(RM.RequirementID)) + '/' AS ShareUrl
			,(Select [URLName]  from [dbo].[WebsiteURL] where [URLID] = 3) + LTRIM(STR(RM.RequirementID)) AS ShareUrl  
			,CM.CityName AS RequirementCityName
			,SM.StateShortName AS RequirementState
			,ZCM.ZIPCode AS RequirementZipcode
			,SimilarKeywords = ''
			 --CASE WHEN @Keywords IS NOT NULL THEN (SELECT STUFF((
				--SELECT DISTINCT TOP 12   ', ' + JT.JobTitleText 
				-- FROM JobTitleMASter JT WITH(NOLOCK) 
				--WHERE CONTAINS(JT.JobTitleText,@Keywords) FOR XML PATH('') ),1,1,'')) 
				--ELSE '' END
		FROM #TempRequirementIDs bsm 
			INNER JOIN RequirementMASter RM WITH (NOLOCK) on bsm.RequirementID=rm.RequirementID
			LEFT OUTER JOIN RequirementLocation RL WITH (NOLOCK) ON RM.RequirementID = RL.RequirementID
			LEFT OUTER JOIN AddressMASter AM WITH (NOLOCK) ON RL.AddressID = AM.AddressID
			LEFT OUTER JOIN ZIPCodeMASter ZCM WITH (NOLOCK) ON AM.ZIPCodeID = ZCM.ZIPCodeID
			LEFT OUTER JOIN CityMASter CM WITH (NOLOCK) ON ZCM.CityID = CM.CityID
			LEFT OUTER JOIN StateMASter SM WITH (NOLOCK) ON CM.StateID = SM.StateID
			LEFT OUTER JOIN JobTitleMASter JT WITH (NOLOCK) ON RM.JobTitleID = JT.JobTitleID 
			LEFT OUTER JOIN RequirementDates RD WITH (NOLOCK) ON RD.RequirementID = RM.RequirementID      
			LEFT OUTER JOIN RequirementRate RR WITH (NOLOCK) ON RR.RequirementID = RM.RequirementID      
			LEFT OUTER JOIN Selection S WITH (NOLOCK) ON S.RequirementID = RM.RequirementID and S.CandidateID=bsm.CandidateID     
			LEFT OUTER JOIN SingleSelection SS WITH (NOLOCK) ON SS.SelectionID = S.SelectionID
			
			LEFT OUTER JOIN MultipleSelection MS WITH(NOLOCK) ON Ms.SelectionID = S.SelectionID and MS.ActionTaken = SS.ActionID and MS.ActionTaken = 7
			LEFT OUTER JOIN OfferAcceptedTXN OAT  WITH(NOLOCK) ON OAT.MultipleSelectionID = Ms.MultipleSelectionID
			LEFT OUTER JOIN OfferAcceptedMaster OAM WITH(NOLOCK) ON OAM.OfferAcceptedID = OAT.OfferAcceptedID

			LEFT OUTER JOIN ActionMaster ACM WITH (NOLOCK) ON ACM.ActionID = SS.ActionID 
			LEFT OUTER JOIN CategoryMaster CTM WITH (NOLOCK) ON CTM.CategoryID = RM.CategoryID
			LEFT OUTER JOIN RequirementUserTxn RUT WITH (NOLOCK) ON RUT.RequirementID = RM.RequirementID
			LEFT OUTER JOIN UserMaster UM WITH (NOLOCK) ON RUT.TeamLead = um.UserID
		ORDER BY bsm.RequirementID DESC
		OFFSET @FirstRec ROWS  FETCH  NEXT @PageSize Rows ONLY 
		OPTION(RECOMPILE);
             SET NOCOUNT OFF;
         END TRY
         BEGIN CATCH
             EXEC dbo.uspErrorHandling;
         END CATCH;
     END;

GO

