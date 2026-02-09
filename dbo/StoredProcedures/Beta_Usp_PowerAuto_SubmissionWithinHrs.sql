
CREATE PROCEDURE [dbo].[Beta_Usp_PowerAuto_SubmissionWithinHrs]
-- =============================================
-- Author :Sandip Patel
-- Create date : 22Nov2023
-- Description : Fetch Submission Within Hrs summary
-- EXEC [dbo].[Beta_Usp_PowerAuto_SubmissionWithinHrs]  
--==============================================
--Change history 
--Sr no       Name               date              Changes                                  Reason 
 --==============================================
 @CompanyID int  = 0
AS
BEGIN
	BEGIN TRY

	SELECT   AccountManager,SDM,RecruiterID,RecruiterName,
			-- 'sandippatel@rangam.com' as UserEmail
			 UserEmail,RequirementID,RequirementCode
				,RequirementAssigned,Answered,CreatedDate,RequirementAssignDate,ActionTakenDate,ZeroSubmissionWithin4Hours,ClientName
			FROM ZeroSubmissionWithin4Hrs WHERE IsSendNotification = 0

		UPDATE ZeroSubmissionWithin4Hrs SET IsSendNotification = 1  WHERE IsSendNotification = 0
  
	END TRY
	BEGIN CATCH 
    EXEC uspErrorHandling
	END CATCH
END

GO

