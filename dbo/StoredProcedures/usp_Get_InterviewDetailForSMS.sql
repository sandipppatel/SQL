

CREATE PROCEDURE [usp_Get_InterviewDetailForSMS]
-- =============================================
-- Author		: Shailesh Desai
-- Create date	: 08-12-2017
-- Description	: Get Interview Date Time 
-- Parameters	: Exec [usp_Get_InterviewDetailForSMS]  1098858 , 46055
						/*Parameters will pass soon*/
-- =============================================
 
 @CandidateID INT =NULL
,@RequirementID INT = NULL

AS
BEGIN
	BEGIN TRY
	SET NOCOUNT ON;

	  			SELECT TOP 1 ID.InterviewDateTime,ID.InterviewType
				FROM InterviewDetail ID WITH(NOLOCK)
				Inner Join InterviewTXN IT With(NOLOCK) ON IT.InterviewID = ID.InterviewID
				Inner Join MultipleSelection MS With(NOLOCK) ON MS.MultipleSelectionID = IT.MultipleSelectionID
				INNER JOIN Selection S WITH (NOLOCK) ON S.SelectionID = MS.SelectionID
				Where S.CandidateID = @CandidateID 
						AND S.RequirementID = @RequirementID
				Order By ID.InterviewDateTime DESC
		 
	END TRY       
		  BEGIN CATCH
			 EXEC dbo.uspErrorHandling 
		END CATCH;
END

GO

