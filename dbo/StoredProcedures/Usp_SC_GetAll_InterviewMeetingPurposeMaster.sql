
CREATE PROCEDURE [Usp_SC_GetAll_InterviewMeetingPurposeMaster]
-- =============================================
-- Author		: Haresh Kyada
-- Create date	: 06/28/2022
-- Description	: Get All Record of interview meeting purpose
-- =============================================	
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		SELECT InterviewMeetingPurposeID
			,MeetingPurpose
			,COUNT(0) OVER () AS TotalCount
		FROM InterviewMeetingPurposeMaster WITH (NOLOCK)
		
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

