

CREATE PROCEDURE [Usp_SC_Get_InterviewAttendeesTxn]
-- =============================================
-- Author		:	Haresh Kyada
-- Create date	:	06/07/2022
-- Description	:	Get Job Requirements
-- EXEC Usp_SC_Get_InterviewAttendeesTxn 90
-- =============================================
-- Add the parameters for the stored procedure here
@InterviewID INT = 0,
@InterviewDetailID INT=0
AS
     BEGIN
         SET NOCOUNT ON;
            BEGIN TRY
	             SELECT 
				    ITA.InterviewAttendeesTxnID
					,ITA.ClientHiringManagerID
					,ITA.InterviewID
					,ITA.IsConfirm
					,Email
					,ClientHiringManagerName
					,Identifier=ISNULL(TZ.Identifier,'Eastern Standard Time')
		         FROM InterviewAttendeesTxn ITA WITH (NOLOCK) 
					INNER JOIN ClientHiringManagerMaster CHM WITH (NOLOCK) 
						ON CHM.ClientHiringManagerID=ITA.ClientHiringManagerID
					INNER JOIN ClientUserTxn CTA WITH(NOLOCK)
						ON CTA.ClientHiringManagerID=ITA.ClientHiringManagerID
					LEFT JOIN InterviewDetail ID WITH(NOLOCK)
						ON ID.InterviewDetailID=ITA.InterviewDetailID
					LEFT JOIN TimeZone TZ WITH(NOLOCK) 
						ON TZ.Id=ID.TimeZoneId
		         WHERE ITA.InterviewID = @InterviewID
				 AND ITA.InterviewDetailID=@InterviewDetailID
            END TRY
         BEGIN CATCH
             EXEC dbo.Usperrorhandling;
         END CATCH;
         SET NOCOUNT OFF;
     END

GO

