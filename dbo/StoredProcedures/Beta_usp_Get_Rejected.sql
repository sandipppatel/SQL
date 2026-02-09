CREATE PROCEDURE [Beta_usp_Get_Rejected] 
--Author		: Haresh
--Created On	: 01/03/2019
--Description	: Offere Received details...............
--Parameters	: EXEC  [dbo].[Beta_usp_Get_Rejected] @CompanyID=1,@RejectedID=1,@SelectionID=1
@CompanyID TINYINT=0
,@RejectedID INT = 0
,@SelectionID INT =0
AS
BEGIN
  BEGIN TRY
    SET NOCOUNT ON

		IF(@RejectedID <> 0)			
			BEGIN
				SELECT
					RM.RejectedID
					,RM.RejectedComment
					,RM.RejectedFromAction
					,RM.MultipleSelectionID
					,RM.ReasonID
					,MS.ActionTaken
					,MS.ActionTakenDate
					,MS.UserID
					,S.RequirementID
					,S.CandidateID
					,S.SelectionID		
					,CM.ClientAccountTypeID
				FROM [dbo].RejectedMaster RM WITH (NOLOCK) 
					LEFT OUTER JOIN MultipleSelection MS WITH (NOLOCK) ON RM.MultipleSelectionID = MS.MultipleSelectionID
					LEFT JOIN Selection S WITH(NOLOCK) ON S.SelectionID=Ms.SelectionID
					LEFT JOIN RequirementMaster RMM WITH (NOLOCK) ON RMM.RequirementID = S.RequirementID
					LEFT JOIN ClientMaster CM WITH (NOLOCK) ON RMM.ClientID = CM.ClientID
				WHERE RM.RejectedID = @RejectedID AND RM.CompanyID=@CompanyID
			END

		ELSE IF (@SelectionID<>0)
			BEGIN
				SELECT					
					MS.MultipleSelectionID
					,MS.ActionTaken
					,MS.ActionTakenDate
					,MS.UserID
					,MS.SelectionID
					,SS.RequirementID
					,SS.CandidateID
					,CM.ClientAccountTypeID
				FROM [dbo].Selection SS WITH (NOLOCK) 
					LEFT JOIN MultipleSelection MS WITH (NOLOCK) ON SS.SelectionID = MS.SelectionID
					LEFT JOIN RequirementMaster RMM WITH (NOLOCK) ON RMM.RequirementID = SS.RequirementID
					LEFT JOIN ClientMaster CM WITH (NOLOCK) ON RMM.ClientID = CM.ClientID 					
				WHERE MS.SelectionID = @SelectionID AND MS.ActionTaken=3
				AND SS.CompanyID=@CompanyID
			END

	SET NOCOUNT OFF
	END TRY
	BEGIN CATCH
		EXEC uspErrorHandling
	END CATCH;
END

GO

