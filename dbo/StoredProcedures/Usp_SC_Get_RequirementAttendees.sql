
CREATE PROCEDURE [Usp_SC_Get_RequirementAttendees]
-- =============================================
-- Author		:	Sunil Patel
-- Create date	:	22/07/2022
-- Description	:	Get Attendees in interivew schedule
-- EXEC Usp_SC_Get_RequirementAttendees 33546,0
-- =============================================
-- Add the parameters for the stored procedure here
@RequirementID INT = 0,
@LoginHiringManagerID INT = 0
AS
     BEGIN
         SET NOCOUNT ON;
            BEGIN TRY
	             SELECT 	
					CHM.Email,
					ITA.ClientHiringManagerID,
					CHM.ClientHiringManagerName					
		         FROM RequirementHiringManagerTxn ITA WITH (NOLOCK) 
					INNER JOIN ClientHiringManagerMaster CHM WITH (NOLOCK) 
						ON CHM.ClientHiringManagerID=ITA.ClientHiringManagerID
					--INNER JOIN ClientUserTxn CTA WITH(NOLOCK)
					--	ON CTA.ClientHiringManagerID=ITA.ClientHiringManagerID					
		         WHERE ITA.RequirementID = @RequirementID AND ITA.ClientHiringManagerID<>@LoginHiringManagerID
            END TRY
         BEGIN CATCH
             EXEC dbo.Usperrorhandling;
         END CATCH;
         SET NOCOUNT OFF;
     END

GO

