
CREATE PROCEDURE [usp_SAPerformance_Report] 
/*
	Author: Shailesh Desai / SANDIP PATEL
	Created On : 19-06-2017
	Decription : View Report summsry of SA Performance...
	Parameters : Exec usp_SAPerformance_Report 0, '01/01/2016', '01/31/2016'

				Exec usp_SAPerformance_Report 1072, '01/06/2017', '20/06/2017'
	Desc : review and replace mail count,call count ,made call TR/TL count 
*/

    @UserID INT= 0, 
    @StartDate DATETIME= NULL, 
    @EndDate DATETIME= NULL  
	
AS
BEGIN
    BEGIN TRY
        SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;
        IF @StartDate IS NULL
            BEGIN
                SET @StartDate = DATEADD(q, DATEDIFF(q, 0, GETDATE()), 0);--startdate of current quarter
            END;

        IF @EndDate IS NULL
            BEGIN
                SET @EndDate = DATEADD(dd, -1, DATEADD(qq, DATEDIFF(qq, 0, GETDATE()) + 1, 0));--enddate of current quarter
            END;
        ELSE
            BEGIN
                SET @EndDate = DATEADD(DD, 1, @EndDate);
            END;
        
		
		SELECT 
				x.UserID
				,um.DisplayUserName
				 ,TotalCallsSetBySA=sum(x.TotalCallsSetBySA)
				 ,CallsMadeByTRTL=sum(x.CallsMadeByTRTL)
				 ,RemainingCalls=sum(x.TotalCallsSetBySA)-sum(x.CallsMadeByTRTL)
				 ,EmailSent=sum(x.EmailSent)
				 ,Assessment=sum(x.Assessment)
				 ,Submission=sum(x.Submission)
				 ,Shortlisted=sum(x.Shortlisted)
				 ,Interview=sum(x.Interview)
				 ,OfferReceived=sum(x.OfferReceived)
				 ,Hired=sum(x.Hired)
				 ,LM.LocationName
				 ,DateOfJoining = (
					   SELECT TOP 1 UserActiveFromDate
					   FROM UserActiveFrom UAF WITH (NOLOCK)
					   WHERE UAF.UserID = X.UserID
					   )
	 FROM Selection s  WITH (NOLOCK)
	 INNER JOIN (
		SELECT s.RequirementID
			,ms.ActionTakenDate
			,ms.ActionTaken
			,mf.MultipleSelectionID
			,mf.UserID
			,ms.SelectionID
			,TotalCallsSetBySA =(
							SELECT COUNT(SubS.PriorityID)
								FROM Selection SubS WITH (NOLOCK) 								
							WHERE SubS.PriorityID = 1
								 AND SubS.CandidateID = S.CandidateID
								 AND SubS.RequirementID = S.RequirementID
						 )
			,CallsMadeByTRTL =(
						SELECT COUNT(DISTINCT cct.CandidateID)
								FROM CandidateCallConversationTxn cct WITH (NOLOCK)
									INNER JOIN Selection SubS WITH (NOLOCK) 
										ON SubS.CandidateID=cct.CandidateID
											AND SubS.RequirementID=cct.RequirementID
								WHERE SubS.PriorityID = 1
									AND SubS.RequirementID =S.RequirementID
									AND SubS.CandidateID=S.CandidateID	
						 )
			,EmailSent=(SELECT COUNT(etc.EmailToCandidateID)
            					FROM  EmailToCandidate etc WITH (NOLOCK) 
									INNER JOIN EmailToCandidateTxn ECT WITH(NOLOCK) 
										ON ETC.EmailToCandidateID = ECT.EmailToCandidateID
            						WHERE etc.UserID = mf.UserID
										AND etc.RequirementID=S.RequirementID
										AND ECT.CandidateID=S.CandidateID	
									)	
			,Assessment=(SELECT COUNT(0) FROM MultipleSelection ms WITH (NOLOCK) 
						WHERE mf.UserID=ms.UserID 
						and ms.SelectionID=s.SelectionID 
						AND CAST(ms.ActionTakenDate AS DATE)
							BETWEEN CAST(ISNULL(@StartDate, ms.ActionTakenDate) AS DATE) 
							AND CAST(ISNULL(@EndDate, ms.ActionTakenDate) AS DATE)						
						)
			,Submission=(SELECT COUNT(0) FROM MultipleSelection ms WITH (NOLOCK) 
								INNER JOIN SubmissionTXN stxn WITH (NOLOCK) 
									ON ms.MultipleSelectionID = stxn.MultipleSelectionID 
								INNER JOIN SubmissionMaster subm WITH (NOLOCK) 
									ON stxn.SubmissionID = subm.SubmissionID
						WHERE ms.MultipleSelectionID=mf.MultipleSelectionID 
							AND ms.ActionTaken=3 AND subm.SubmissionStatus=2
						)
			,Shortlisted=(SELECT COUNT(0) FROM MultipleSelection ms WITH (NOLOCK) WHERE ms.MultipleSelectionID=mf.MultipleSelectionID 
					and ms.ActionTaken=4 )
			,Interview=(SELECT COUNT(0) FROM MultipleSelection ms WITH (NOLOCK)  WHERE ms.MultipleSelectionID=mf.MultipleSelectionID 
					and ms.ActionTaken=5 )
			,OfferReceived=(SELECT COUNT(0) FROM MultipleSelection ms WITH (NOLOCK)  WHERE ms.MultipleSelectionID=mf.MultipleSelectionID 
					and ms.ActionTaken=6 )
			,Hired=(SELECT COUNT(0) FROM MultipleSelection ms WITH (NOLOCK)  WHERE ms.MultipleSelectionID=mf.MultipleSelectionID 
					and ms.ActionTaken=7 )
		FROM Selection s WITH (NOLOCK) 
			INNER JOIN MultipleSelection ms  WITH (NOLOCK) ON ms.SelectionID=s.SelectionID
			INNER JOIN (
				SELECT msmax.MultipleSelectionID, 
								ms.SelectionID,
								ms.UserID,
								msmax.ActionTakenDate,
								msmax.ActionTaken
								FROM MultipleSelection MS WITH(nolock)
									INNER JOIN Selection s WITH(nolock) on s.SelectionID=ms.SelectionID
									INNER JOIN (
										SELECT SelectionID=MAX(selectionID)
										,MultipleSelectionID=MAX(MSmax.MultipleSelectionID)
										,ActionTakenDate=MAX(ActionTakenDate)
										,ActionTaken=MAX(MSmax.ActionTaken)
											From MultipleSelection MSmax WITH(NOLOCK)
											INNER Join(
													   SELECT ROW_NUMBER() OVER(Partition by Selectionid order by  MSmax1.ActionTaken desc) RN, 
														  MultipleSelectionID, MSmax1.ActionTaken
															 From MultipleSelection MSmax1 WITH(NOLOCK)
																WHERE CAST(MSmax1.ActionTakenDate AS DATE)
																BETWEEN CAST(ISNULL(@StartDate, MSmax1.ActionTakenDate) AS DATE) 
																AND CAST(ISNULL(@EndDate, MSmax1.ActionTakenDate) AS DATE)	 ) X1
														  ON X1.MultipleSelectionID = MSmax.MultipleSelectionID and X1.RN = 1
												WHERE CAST(MSmax.ActionTakenDate AS DATE)
												BETWEEN CAST(ISNULL(@StartDate, MSmax.ActionTakenDate) AS DATE) 
												AND CAST(ISNULL(@EndDate, MSmax.ActionTakenDate) AS DATE)											
										GROUP BY SelectionID
									)msmax ON msmax.SelectionID=ms.SelectionID
									INNER JOIN UserMaster USM WITH(NOLOCK) ON MS.UserID = USM.UserID
									WHERE RoleID = 10 
										AND USM.IsActive =1 
										AND ms.ActionTaken=1
										AND ((@UserID = 0 AND 1 = 1)
										OR (@UserID > 0 AND MS.UserID = @UserID))
				)mf on mf.MultipleSelectionID=ms.MultipleSelectionID		
			)x on  x.SelectionID=s.SelectionID
			INNER JOIN RequirementMaster RM WITH(NOLOCK)
						ON rm.RequirementID=x.RequirementID
					INNER JOIN ClientMaster cm WITH(NOLOCK)
						ON CM.ClientID=RM.ClientID
					INNER JOIN JobTitleMaster JTM WITH(NOLOCK)
						ON JTM.JobTitleID=RM.JobTitleID
					inner join UserMaster um  WITH(NOLOCK)
						on um.UserID=x.UserID
					inner join LocationMaster LM WITH(NOLOCK) 
						ON LM.LocationID = um.LocationID
				 GROUP BY x.UserID,um.DisplayUserName,LM.LocationName
				ORDER BY UM.DISPLAYUSERNAME ASC;
    END TRY
    BEGIN CATCH
        EXEC uspErrorHandling;
    END CATCH;
END;

GO

