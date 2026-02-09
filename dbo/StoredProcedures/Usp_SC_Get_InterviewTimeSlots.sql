

CREATE PROCEDURE [Usp_SC_Get_InterviewTimeSlots]
-- =============================================
-- Author:		Vishakha Thorave
-- Create date:	18 May 2022
-- Description:	Get Job Requirements
-- EXEC Usp_SC_Get_InterviewTimeSlots 2200
-- =============================================
-- Add the parameters for the stored procedure here
@InterviewDetailID INT = 0
AS
     BEGIN
         SET NOCOUNT ON;
            BEGIN TRY

	             select 
					iSlot.InterviewTimeSlotTxnID,
                     iSlot.InterviewID,
                     iSlot.InterviewStartTime,
                     iSlot.InterviewEndTime,
                     iSlot.InterviewDateTime,
					 convert(varchar,iSlot.InterviewDateTime ,107) as  StringInterviewDateTime
					 ,InterviewAppeal
					 ,InterviewDetailID
		         from InterviewTimeSlotTxn iSlot with (noLock) 
					Inner join InterviewMaster IM WITH(NOLOCK)
						ON IM.InterviewID=iSlot.InterviewID
		        where iSlot.InterviewDetailID = @InterviewDetailID AND IsActive=1	
				 							 			             
            END TRY
         BEGIN CATCH
             EXEC dbo.Usperrorhandling;
         END CATCH;
         SET NOCOUNT OFF;
     END

GO

