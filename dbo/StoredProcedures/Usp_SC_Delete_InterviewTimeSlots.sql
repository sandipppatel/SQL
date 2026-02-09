
CREATE PROCEDURE [Usp_SC_Delete_InterviewTimeSlots]
-- =============================================
-- Author:		Haresh Kyada
-- Create date:	06/28/2022
-- Description:	delete interview time slot
-- EXEC Usp_SC_Delete_InterviewTimeSlots 2203
-- =============================================
-- Add the parameters for the stored procedure here
@InterviewTimeSlotTxnID INT = 0
AS
     BEGIN
         SET NOCOUNT ON;
            BEGIN TRY
	             DELETE FROM InterviewTimeSlotTxn 
		         WHERE InterviewTimeSlotTxnID = @InterviewTimeSlotTxnID
				 SELECT 1
            END TRY
         BEGIN CATCH
			SELECT -1
			EXEC dbo.Usperrorhandling;
         END CATCH;
         SET NOCOUNT OFF;
     END

GO

