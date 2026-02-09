CREATE FUNCTION [dbo].[UDF_SC_GetCurrentStatusCandidateByCompany]
(@CompanyID INT,
@StatusName VARCHAR(300)
)
-- Author:      Nevish Jariwala
-- Date:        27-07-2023
-- Description: Funtion to get specific status Candidates by Company/Support Provider
RETURNS @Result TABLE
(CandidateID        INT
)
AS
     BEGIN
		Declare @tmpAssessmentData TABLE (CandidateID INT, CompanyID INT, ActionTaken INT, MultipleSelectionID INT, UserID INT);
		Declare @tmpStatus TABLE (ID INT IDENTITY(1,1), Status VARCHAR(50));
		Declare @min INT = 0, @max INT = 0;
		Declare @sname VARCHAR(50) = '';

		INSERT INTO @tmpStatus(Status)
		SELECT [value] FROM STRING_SPLIT(@StatusName, ',')

		INSERT INTO @tmpAssessmentData(CandidateID, CompanyID, ActionTaken, MultipleSelectionID, UserID)
		SELECT S.CandidateID, CCM.CompanyID, MS.ActionTaken, MS.MultipleSelectionID, MS.UserID
		FROM MultipleSelection MS WITH(NOLOCK)
			INNER JOIN Selection S WITH(NOLOCK) ON MS.SelectionID = S.SelectionID
			INNER JOIN CandidateCompanyMaster CCM WITH (NOLOCK) ON S.CandidateID = CCM.CandidateID
		WHERE CCM.CompanyID = @CompanyID

		SELECT @min = MIN(ID), @max = MAX(ID)
		FROM @tmpStatus

		WHILE @min <= @max
		BEGIN
			SELECT @sname = Status
			FROM @tmpStatus
			WHERE ID = @min;

			IF @sname = 'Candidate Applied'
			BEGIN
				INSERT INTO @Result(CandidateID)
				SELECT 
					DISTINCT tmpa.CandidateID
				FROM CandidateSelfApplied CSA WITH(NOLOCK) 
				INNER JOIN @tmpAssessmentData tmpa ON CSA.MultipleSelectionID = tmpa.MultipleSelectionID
				WHERE tmpa.ActionTaken in (2,3)
			END
			ELSE IF @sname = 'Provider Applied'
			BEGIN
				INSERT INTO @Result(CandidateID)
				SELECT 
					DISTINCT tmpa.CandidateID
				FROM @tmpAssessmentData tmpa
				INNER JOIN UserMaster AssessmentUser WITH(NOLOCK) ON AssessmentUser.UserID = tmpa.UserID AND AssessmentUser.CompanyID = tmpa.CompanyId
				WHERE tmpa.ActionTaken in (2,3)
			END
			ELSE IF @sname = 'Submitted by Rangam'
			BEGIN
				INSERT INTO @Result(CandidateID)
				SELECT 
					DISTINCT tmpa.CandidateID
				FROM @tmpAssessmentData tmpa
				INNER JOIN UserMaster AssessmentUser WITH(NOLOCK) ON AssessmentUser.UserID = tmpa.UserID AND AssessmentUser.CompanyID <> tmpa.CompanyId
				WHERE tmpa.ActionTaken in (2,3)
			END
			ELSE IF @sname = 'Shortlisted'
			BEGIN
				INSERT INTO @Result(CandidateID)
				SELECT 
					tmpa.CandidateID
				FROM @tmpAssessmentData tmpa
				INNER JOIN ShortlistedMaster ShortM WITH(NOLOCK) ON ShortM.MultipleSelectionID = tmpa.MultipleSelectionID 
				WHERE tmpa.ActionTaken = 4
			END
			ELSE IF @sname = 'Interview in Progress'
			BEGIN
				INSERT INTO @Result(CandidateID)
				SELECT 
					tmpa.CandidateID
				FROM @tmpAssessmentData tmpa
				INNER JOIN InterviewTxn iTxn WITH(NOLOCK) ON itxn.MultipleSelectionID = tmpa.MultipleSelectionID
				INNER JOIN InterviewMaster IM WITH(NOLOCK) ON IM.InterviewID = iTxn.InterviewID
				INNER JOIN InterviewResultMaster IRM WITH(NOLOCK) ON IRM.InterviewResultID = IM.InterviewResultID
				WHERE tmpa.ActionTaken = 5 AND IRM.InterviewResultID = 1
			END
			ELSE IF @sname = 'Interview Completed'
			BEGIN
				INSERT INTO @Result(CandidateID)
				SELECT 
					tmpa.CandidateID
				FROM @tmpAssessmentData tmpa
				INNER JOIN InterviewTxn iTxn WITH(NOLOCK) ON itxn.MultipleSelectionID = tmpa.MultipleSelectionID
				INNER JOIN InterviewMaster IM WITH(NOLOCK) ON IM.InterviewID = iTxn.InterviewID
				INNER JOIN InterviewResultMaster IRM WITH(NOLOCK) ON IRM.InterviewResultID = IM.InterviewResultID
				WHERE tmpa.ActionTaken = 5 AND IRM.InterviewResultID = 3
			END
			ELSE IF @sname = 'Offer Sent'
			BEGIN
				INSERT INTO @Result(CandidateID)
				SELECT 
					tmpa.CandidateID
				FROM @tmpAssessmentData tmpa
				INNER JOIN OfferReceivedTxn orTxn WITH(NOLOCK) ON orTxn.MultipleSelectionID = tmpa.MultipleSelectionID
				INNER JOIN OfferReceivedMaster ORM WITH(NOLOCK) ON ORM.OfferReceivedID = orTxn.OfferReceivedID
				WHERE tmpa.ActionTaken = 6
			END
			ELSE IF @sname = 'Offer Accepted'
			BEGIN
				INSERT INTO @Result(CandidateID)
				SELECT 
					tmpa.CandidateID
				FROM @tmpAssessmentData tmpa
				INNER JOIN OfferAcceptedTXN OATxn WITH(NOLOCK) ON OATxn.MultipleSelectionID = tmpa.MultipleSelectionID
				INNER JOIN OfferAcceptedMaster OAM WITH(NOLOCK) ON OAM.OfferAcceptedID = OATxn.OfferAcceptedID
				WHERE tmpa.ActionTaken = 7
			END
			ELSE IF @sname = 'Not Selected'
			BEGIN
				INSERT INTO @Result(CandidateID)
				SELECT 
					tmpa.CandidateID
				FROM @tmpAssessmentData tmpa
				INNER JOIN RejectedMaster RM WITH(NOLOCK) ON tmpa.MultipleSelectionID = RM.MultipleSelectionID
				WHERE tmpa.ActionTaken = 9
			END
			ELSE IF @sname = 'Withdrawn'
			BEGIN
				INSERT INTO @Result(CandidateID)
				SELECT 
					tmpa.CandidateID
				FROM @tmpAssessmentData tmpa
				INNER JOIN WithdrawMaster WM WITH(NOLOCK) ON tmpa.MultipleSelectionID = WM.MultipleSelectionID
				WHERE tmpa.ActionTaken = 10
			END

			SET @min = @min + 1;
        END 
		RETURN;
	END;

GO

