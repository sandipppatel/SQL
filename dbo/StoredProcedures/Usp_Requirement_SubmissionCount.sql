CREATE PROCEDURE [Usp_Requirement_SubmissionCount] 
/*
Author		:	Haresh
Created ON.	:	09-NOV-2015
Description :	Get Requirement Assign to User
Parameter	:	exec [Usp_Requirement_SubmissionCount]
				@RequirementIDs = NULL, 
				
*/
@RequirementID int = 0

AS

BEGIN
  BEGIN TRY
    
	select	RM.RequirementID, 
		Owners=stuff((Select ', '+  UM.DisplayUserName from RequirementAssignTxn RAS WITH (NOLOCK) 
			inner join UserMaster UM WITH (NOLOCK) on UM.UserID=RAS.USERID where  RAS.RequirementID = RM.RequirementID for XML Path('')),1,1,'')
		
		,isnull(TSubmission.TotalSubmission,0) as TotalSubmission,
		isnull(RTS.ReadyToSubmit,0) ReadyToSubmit,
		isnull(ASb.ActiveSubmission,0) ActiveSubmission, 
		isnull(CASE 
		WHEN PositionsOpened = 0
			OR PositionsOpened IS NULL
		THEN	CASE 
					WHEN Slots = 0
						OR Slots IS NULL
						THEN 1 - ( isnull(ASb.ActiveSubmission,0) )
					ELSE Slots - ( isnull(ASb.ActiveSubmission,0) )
					END
		ELSE	CASE 
				WHEN Slots = 0
					OR Slots IS NULL
					THEN PositionsOpened - ( isnull(ASb.ActiveSubmission,0)	)
				ELSE (PositionsOpened * Slots) - ( isnull(ASb.ActiveSubmission,0) )
				END
		END,0) AS RequiredSubmission, 
			 (SELECT COUNT(requirementID) 
                            FROM dbo.vw_EmailReceiveFromSvcRequirement With(NOLOCK)
                            where RequirementID is not null and RequirementID=rm.RequirementID)as MailIn,
		(SELECT COUNT(requirementID) 
                            FROM dbo.vw_EmailToCandidate With(NOLOCK)
                            where RequirementID is not null and RequirementID=rm.RequirementID) as MailOut

		  
		FROM RequirementMASter RM WITH (NOLOCK) 
				  LEFT OUTER JOIN RequirementLocation RL WITH (NOLOCK) ON RM.RequirementID = RL.RequirementID
				  Left Outer Join 
				  (
					SELECT S.RequirementID,COUNT(0) AS TotalSubmission
						FROM dbo.Selection AS S WITH (NOLOCK) 
							INNER JOIN dbo.SingleSelection AS SS WITH (NOLOCK) ON SS.SelectionID = S.SelectionID
							INNER JOIN dbo.MultipleSelection AS MS WITH (NOLOCK) ON S.SelectionID = MS.SelectionID 
							INNER JOIN dbo.SubmissionTXN AS ST WITH (NOLOCK) ON ST.MultipleSelectionID = MS.MultipleSelectionID 
							INNER JOIN dbo.SubmissionMaster AS SM WITH (NOLOCK) ON SM.SubmissionID = ST.SubmissionID
						WHERE (SS.ActionID >= 3) 
							AND (SS.ActionID NOT IN (8, 9)) 
							AND SM.SubmissionStatus = 2
					Group by S.RequirementID
					) AS TSubmission on TSubmission.RequirementID = RM.RequirementID   
				 Left outer join
				(
					SELECT Count(0) ReadyToSubmit, s.RequirementID
					FROM dbo.Selection S WITH (NOLOCK)
					INNER JOIN dbo.SingleSelection SS WITH (NOLOCK) ON SS.SelectionID = S.SelectionID
					INNER JOIN dbo.MultipleSelection MS WITH (NOLOCK) ON MS.SelectionID = S.SelectionID
					INNER JOIN dbo.SubmissionTXN ST WITH (NOLOCK) ON ST.MultipleSelectionID = MS.MultipleSelectionID
					INNER JOIN dbo.SubmissionMaster SM WITH (NOLOCK) ON SM.SubmissionID = ST.SubmissionID
					WHERE ss.ActionID = 3
						AND SM.SubmissionStatus = 1
					group by s.RequirementID 
				) AS RTS on RTS.RequirementID = RM.RequirementID	
				
                LEFT OUTER JOIN
                (
						SELECT  Count(0) ActiveSubmission, S.RequirementID
						FROM dbo.Selection S WITH (NOLOCK)
						Inner JOIN dbo.SingleSelection SS WITH (NOLOCK) ON SS.SelectionID = S.SelectionID
						INNER JOIN dbo.MultipleSelection MS WITH (NOLOCK) ON s.SelectionID = MS.SelectionID
						INNER JOIN dbo.SubmissionTXN ST WITH (NOLOCK) ON ST.MultipleSelectionID = MS.MultipleSelectionID
						INNER JOIN dbo.SubmissionMaster SM WITH (NOLOCK) ON SM.SubmissionID = ST.SubmissionID
						WHERE MS.ActionTaken >= 3 and ss.ActionID>=3 and SS.ActionID NOT in (8,9,10)
							AND SM.SubmissionStatus = 2  	
						 group by S.RequirementID  
                )  AS ASb on ASb.RequirementID = RM.RequirementID  
                where RM.RequirementID=@RequirementID

    
  END TRY
  BEGIN CATCH
    EXEC uspErrorHandling
  END CATCH;
END

GO

