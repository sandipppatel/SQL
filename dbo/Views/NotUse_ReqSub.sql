
CREATE VIEW [dbo].[NotUse_ReqSub]  
AS
SELECT  RM.RequirementID , isnull(TS.TotalSubmission,0) TotalSubmission, isnull(RTS.ReadyToSubmit,0) ReadyToSubmit, isnull(ASb.ActiveSubmission,0) ActiveSubmission, 
isnull(CASE 
		WHEN PositionsOpened = 0
			OR PositionsOpened IS NULL
		THEN	CASE 
					WHEN Slots = 0
						OR Slots IS NULL
						THEN 1 - ( isnull(RS.RequiredSubmission,0) )
					ELSE Slots - ( isnull(RS.RequiredSubmission,0) )
					END
		ELSE	CASE 
				WHEN Slots = 0
					OR Slots IS NULL
					THEN PositionsOpened - ( isnull(RS.RequiredSubmission,0)	)
				ELSE (PositionsOpened * Slots) - ( isnull(RS.RequiredSubmission,0) )
				END
		END,0) AS RequiredSubmission, 
		isnull(MI.MailIn,0) MailIn, isnull(MU.MailOut,0) MailOut
 FROM dbo.RequirementMaster RM
	left outer join 
	(
		SELECT Count(0) TotalSubmission , s.RequirementID
		FROM dbo.Selection S WITH (NOLOCK)
		INNER JOIN dbo.SingleSelection SS WITH (NOLOCK) ON SS.SelectionID = S.SelectionID
		WHERE ss.ActionID >= 3
			AND SS.ActionID NOT IN (
				8
				,9
				) 
				group by s.RequirementID
			
	) AS TS on  TS.RequirementID = RM.RequirementID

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
			---AND S.RequirementID = RM.RequirementID
		group by s.RequirementID 
	) AS RTS on RTS.RequirementID = RM.RequirementID

	Left outer join
	(
		SELECT Count(0) ActiveSubmission, S.RequirementID  
		FROM dbo.Selection S WITH (NOLOCK)
		INNER JOIN dbo.SingleSelection SS WITH (NOLOCK) ON SS.SelectionID = S.SelectionID
		WHERE ss.ActionID >= 3
			AND SS.ActionID NOT IN (
				8
				,9
				,10
				)
				AND exists (
				SELECT SS.SelectionID
				FROM dbo.Selection SS WITH (NOLOCK)
				INNER JOIN dbo.MultipleSelection MS WITH (NOLOCK) ON SS.SelectionID = MS.SelectionID
				INNER JOIN dbo.SubmissionTXN ST WITH (NOLOCK) ON ST.MultipleSelectionID = MS.MultipleSelectionID
				INNER JOIN dbo.SubmissionMaster SM WITH (NOLOCK) ON SM.SubmissionID = ST.SubmissionID
				WHERE MS.ActionTaken >= 3
					AND SM.SubmissionStatus = 2
					AND S.SelectionID = SS.SelectionID
				) --------------Update by sandip patel	on 2/07/2015
			--AND S.SelectionID IN (
			--	SELECT S.SelectionID
			--	FROM dbo.Selection S WITH (NOLOCK)
			--	INNER JOIN dbo.MultipleSelection MS WITH (NOLOCK) ON S.SelectionID = MS.SelectionID
			--	INNER JOIN dbo.SubmissionTXN ST WITH (NOLOCK) ON ST.MultipleSelectionID = MS.MultipleSelectionID
			--	INNER JOIN dbo.SubmissionMaster SM WITH (NOLOCK) ON SM.SubmissionID = ST.SubmissionID
			--	WHERE MS.ActionTaken >= 3
			--		AND SM.SubmissionStatus = 2
			--		--AND S.RequirementID = RM.RequirementID
			--	)
			 group by S.RequirementID  
		) AS ASb on ASb.RequirementID = RM.RequirementID

	Left Outer join
		
		(
                            SELECT COUNT(requirementID) MailIn , RequirementID
                            FROM dbo.EmailReceiveFromSvcRequirement With(NOLOCK)
                            group by  RequirementID 
                          )
                          AS  MI on MI.RequirementID = RM.RequirementID
	Left outer join
         (
                            SELECT COUNT(requirementID) MailOut, RequirementID
                            FROM dbo.EmailToCandidate
                            group by RequirementID
                          ) 
                          AS MU on MU.RequirementID = RM.RequirementID 
	Left outer join 
		(
		SELECT Count(0) RequiredSubmission, S.RequirementID
			FROM dbo.Selection S WITH (NOLOCK)
			INNER JOIN dbo.SingleSelection SS WITH (NOLOCK) ON SS.SelectionID = S.SelectionID
			WHERE ss.ActionID >= 3
				AND SS.ActionID NOT IN (
					8
					,9
					,10
					)
					AND exists (
					SELECT SS.SelectionID
					FROM dbo.Selection SS WITH (NOLOCK)
					INNER JOIN dbo.MultipleSelection MS WITH (NOLOCK) ON S.SelectionID = MS.SelectionID
					INNER JOIN dbo.SubmissionTXN ST WITH (NOLOCK) ON ST.MultipleSelectionID = MS.MultipleSelectionID
					INNER JOIN dbo.SubmissionMaster SM WITH (NOLOCK) ON SM.SubmissionID = ST.SubmissionID
					WHERE MS.ActionTaken >= 3
						AND SM.SubmissionStatus = 2
						AND SS.SelectionID = S.SelectionID
					)  --------------Update by sandip patel	on 2/07/2015
				--AND S.SelectionID IN (
				--	SELECT S.SelectionID
				--	FROM dbo.Selection S WITH (NOLOCK)
				--	INNER JOIN dbo.MultipleSelection MS WITH (NOLOCK) ON S.SelectionID = MS.SelectionID
				--	INNER JOIN dbo.SubmissionTXN ST WITH (NOLOCK) ON ST.MultipleSelectionID = MS.MultipleSelectionID
				--	INNER JOIN dbo.SubmissionMaster SM WITH (NOLOCK) ON SM.SubmissionID = ST.SubmissionID
				--	WHERE MS.ActionTaken >= 3
				--		AND SM.SubmissionStatus = 2
				--		--AND S.RequirementID = RM.RequirementID
				--	)
				group by S.RequirementID 
		) as RS on RS.RequirementID = RM.RequirementID
--where RM.requirementid  in (259, 24283)


--create UNIQUE CLUSTERED INDEX [IUX_Reqsub]
--ON dbo.ReqSub(RequirementID)
--WITH (FILLFACTOR = 100)
--GO



--create UNIQUE CLUSTERED INDEX [IUX_Reqsub]
--ON dbo.ReqSub(RequirementID)
--WITH (FILLFACTOR = 100)
--GO

GO

