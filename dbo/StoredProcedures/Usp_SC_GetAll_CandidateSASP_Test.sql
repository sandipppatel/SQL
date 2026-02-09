
CREATE PROCEDURE [Usp_SC_GetAll_CandidateSASP_Test]
-- =============================================
-- Author:		Suchit Khunt
-- Create date: 07-04-2022
-- Description:	Get count panel data for the Job Order
-- EXEC [Usp_SC_GetAll_RequirementOrder_CountPanel] 110,3
-- =============================================
-- Change history 
-- SR.NO     Change Date           Changed By          Reason              
-- 1        14/04/2022            Sunil Jadhav       SourcePros Data Marge To SourceAbled Data 
-- =============================================

--DECLARE 
@ClientID AS INT = 0,
@TalentChannelID  AS INT  = 0
AS
BEGIN
	BEGIN TRY
	  SET NOCOUNT ON; 
	  	  DECLARE @db varchar(50) = null

			IF @TalentChannelID > 0
			BEGIN
				Select @Db = DatabaseName from TalentChannel WITH(NOLOCK) where TalentChannelID = @TalentChannelID
			End

			DECLARE @ROrderCountPanel table(
											 TotalJobs int,
											 [Open] int,
											  [Close] int,
											  Assessment int,
											  Prospective int,
											  Submission int,
											  ReadyToSubmit int,
											  Shortlisted int,
											  Interview int,
											  OfferReceived int,
											  OfferAccepted int,
											  NotSubmitted int,
											  Rejected int,
											  Withdraw int
											)
			IF @Db IS NULL  
			BEGIN
				Insert into @ROrderCountPanel(TotalJobs, [Open], [Close],Assessment,Prospective,Submission,ReadyToSubmit,Shortlisted,Interview,OfferReceived,OfferAccepted, NotSubmitted,Rejected,Withdraw )
				EXEC [SourcePros].[dbo].[Usp_SC_GetAll_RequirementOrder_CountPanel] @ClientID

				;WITH ROrderCountPanel AS (
				SELECT  
					COUNT(DISTINCT RM.RequirementID) AS TotalJobs,
					(SELECT COUNT(DISTINCT RM.RequirementID) FROM RequirementMaster RM  WITH (NOLOCK) INNER JOIN RequirementStatusTxn RST WITH (NOLOCK) ON RST.RequirementID = RM.RequirementID WHERE RM.ClientID = @ClientID  AND RST.StatusID = 1) AS [Open],
					(SELECT COUNT(DISTINCT RM.RequirementID) FROM RequirementMaster RM  WITH (NOLOCK) INNER JOIN RequirementStatusTxn RST WITH (NOLOCK) ON RST.RequirementID = RM.RequirementID WHERE RM.ClientID = @ClientID  AND RST.StatusID = 2) AS [Close],
					SUM(CASE  MS.ActionTaken WHEN  1 THEN 1 ELSE 0 END) AS Assessment,
					SUM(CASE ss.ActionID WHEN 2 THEN 1 ELSE 0 END) AS Prospective,
					SUM(CASE WHEN ss.ActionID = 3 AND SM.SubmissionStatus = 2 THEN 1 ELSE 0 END) AS Submission,
					SUM(CASE WHEN ss.ActionID = 3 AND SM.SubmissionStatus = 1 THEN 1 ELSE 0 END) AS ReadyToSubmit,
					SUM(CASE ss.ActionID WHEN 4 THEN 1 ELSE 0 END) AS Shortlisted,
					SUM(CASE ss.ActionID WHEN 5 THEN 1 ELSE 0 END) AS Interview,
					SUM(CASE ss.ActionID WHEN 6 THEN 1 ELSE 0 END) AS OfferReceived,
					SUM(CASE ss.ActionID WHEN 7 THEN 1 ELSE 0 END) AS OfferAccepted,
					SUM(CASE ss.ActionID WHEN 8 THEN 1 ELSE 0 END) AS NotSubmitted,
					SUM(CASE ss.ActionID WHEN 9 THEN 1 ELSE 0 END) AS Rejected,
					SUM(CASE ss.ActionID WHEN 10 THEN 1 ELSE 0 END) AS Withdraw			 
				FROM RequirementMaster RM  WITH (NOLOCK)			
					LEFT OUTER JOIN Selection S WITH (NOLOCK) ON S.RequirementID = RM.RequirementID
					LEFT OUTER JOIN SingleSelection SS WITH (NOLOCK) ON SS.SelectionID = S.SelectionID
					LEFT OUTER JOIN MultipleSelection MS WITH (NOLOCK) ON Ms.SelectionID = SS.SelectionID AND ss.ActionID = Ms.ActionTaken
					LEFT OUTER JOIN MultipleSelection MSUB WITH (NOLOCK) ON MSUB.SelectionID = S.SelectionID AND MSUB.ActionTaken = 3
					LEFT OUTER JOIN SubmissionTXN sTxn WITH (NOLOCK) ON sTxn.MultipleSelectionID = MSUB.MultipleSelectionID
					LEFT OUTER JOIN SubmissionMaster SM WITH (NOLOCK) ON SM.SubmissionID = sTxn.SubmissionID 
					INNER JOIN RequirementStatusTxn RST WITH (NOLOCK) ON RST.RequirementID = RM.RequirementID
				WHERE RM.ClientID = @ClientID 
				GROUP BY RM.ClientID
	
				UNION 
				Select TotalJobs, 
						[Open], 
						[Close],
						Assessment,
						Prospective,
						Submission,
						ReadyToSubmit,
						Shortlisted,
						Interview,
						OfferReceived,
						OfferAccepted, 
						NotSubmitted,
						Rejected,
						Withdraw
					 from @ROrderCountPanel
				)
				Select  SUM (TotalJobs)AS TotalJobs,
						SUM ([Open]) AS [Open],
						SUM([Close]) AS[Close],
						SUM (Assessment)AS Assessment,
						SUM (Prospective)AS Prospective,
						SUM (Submission) AS Submission,
						SUM (ReadyToSubmit)AS ReadyToSubmit,
						SUM  (Shortlisted) AS  Shortlisted,
						SUM (Interview) AS Interview,
						 SUM (OfferReceived) AS OfferReceived,
						SUM (OfferAccepted)AS OfferAccepted,
						 SUM (NotSubmitted)AS NotSubmitted,
						SUM  (Rejected)AS Rejected,
						SUM  (Withdraw)AS Withdraw 
				from ROrderCountPanel

				END
			ELSE if @Db = 'SourceAbled' 
				BEGIN
					SELECT  
					COUNT(DISTINCT RM.RequirementID) AS TotalJobs,
					(SELECT COUNT(DISTINCT RM.RequirementID) FROM RequirementMaster RM  WITH (NOLOCK) INNER JOIN RequirementStatusTxn RST WITH (NOLOCK) ON RST.RequirementID = RM.RequirementID WHERE RM.ClientID = @ClientID  AND RST.StatusID = 1) AS [Open],
					(SELECT COUNT(DISTINCT RM.RequirementID) FROM RequirementMaster RM  WITH (NOLOCK) INNER JOIN RequirementStatusTxn RST WITH (NOLOCK) ON RST.RequirementID = RM.RequirementID WHERE RM.ClientID = @ClientID  AND RST.StatusID = 2) AS [Close],
					SUM(CASE  MS.ActionTaken WHEN  1 THEN 1 ELSE 0 END) AS Assessment,
					SUM(CASE ss.ActionID WHEN 2 THEN 1 ELSE 0 END) AS Prospective,
					SUM(CASE WHEN ss.ActionID = 3 AND SM.SubmissionStatus = 2 THEN 1 ELSE 0 END) AS Submission,
					SUM(CASE WHEN ss.ActionID = 3 AND SM.SubmissionStatus = 1 THEN 1 ELSE 0 END) AS ReadyToSubmit,
					SUM(CASE ss.ActionID WHEN 4 THEN 1 ELSE 0 END) AS Shortlisted,
					SUM(CASE ss.ActionID WHEN 5 THEN 1 ELSE 0 END) AS Interview,
					SUM(CASE ss.ActionID WHEN 6 THEN 1 ELSE 0 END) AS OfferReceived,
					SUM(CASE ss.ActionID WHEN 7 THEN 1 ELSE 0 END) AS OfferAccepted,
					SUM(CASE ss.ActionID WHEN 8 THEN 1 ELSE 0 END) AS NotSubmitted,
					SUM(CASE ss.ActionID WHEN 9 THEN 1 ELSE 0 END) AS Rejected,
					SUM(CASE ss.ActionID WHEN 10 THEN 1 ELSE 0 END) AS Withdraw			 
				FROM RequirementMaster RM  WITH (NOLOCK)			
					LEFT OUTER JOIN Selection S WITH (NOLOCK) ON S.RequirementID = RM.RequirementID
					LEFT OUTER JOIN SingleSelection SS WITH (NOLOCK) ON SS.SelectionID = S.SelectionID
					LEFT OUTER JOIN MultipleSelection MS WITH (NOLOCK) ON Ms.SelectionID = SS.SelectionID AND ss.ActionID = Ms.ActionTaken
					LEFT OUTER JOIN MultipleSelection MSUB WITH (NOLOCK) ON MSUB.SelectionID = S.SelectionID AND MSUB.ActionTaken = 3
					LEFT OUTER JOIN SubmissionTXN sTxn WITH (NOLOCK) ON sTxn.MultipleSelectionID = MSUB.MultipleSelectionID
					LEFT OUTER JOIN SubmissionMaster SM WITH (NOLOCK) ON SM.SubmissionID = sTxn.SubmissionID 
					INNER JOIN RequirementStatusTxn RST WITH (NOLOCK) ON RST.RequirementID = RM.RequirementID
				WHERE RM.ClientID = @ClientID 
				GROUP BY RM.ClientID

				END
			ELSE if @Db = 'SourcePros'
				BEGIN
	
					Insert into @ROrderCountPanel(TotalJobs, [Open], [Close],Assessment,Prospective,Submission,ReadyToSubmit,Shortlisted,Interview,OfferReceived,OfferAccepted, NotSubmitted,Rejected,Withdraw )
					EXEC [SourcePros].[dbo].[Usp_SC_GetAll_RequirementOrder_CountPanel] @ClientID


					Select TotalJobs, [Open], [Close],Assessment,Prospective,Submission,ReadyToSubmit,Shortlisted,Interview,OfferReceived,OfferAccepted, NotSubmitted,Rejected,Withdraw from @ROrderCountPanel
			END	
		  
	  SET NOCOUNT OFF;
	END TRY
	BEGIN CATCH
		EXEC uspErrorHandling;
    END CATCH;
END

GO

