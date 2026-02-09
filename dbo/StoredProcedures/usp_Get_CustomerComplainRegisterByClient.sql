
CREATE PROCEDURE [usp_Get_CustomerComplainRegisterByClient]
-- =============================================
-- Author		: Sandip Patel
-- Create date	: 13-10-2016
-- Description	: Get Single Record of dbo.CustomerComplainRegister
-- Parameters	: Exec [usp_Get_CustomerComplainRegisterByClient] @ClientID=1
-- =============================================
 -- Parameters for CustomerComplainRegister Table
 @ClientID int =0 
AS
BEGIN
	BEGIN TRY
	SET NOCOUNT ON;

  		SELECT		CCR.CustomerComplainRegisterID,
						CM.ClientName, 
						CCR.Complain, 
						CCR.ComplainDate, 
                        CCAD.RootCauseAnalysis, 
						CCAD.CorrectiveAction, 
                        CCAD.DateOfCorrectiveAction, 
						CCAD.PreventativeAction, 
                        CCAD.DateOfPreventativeAction,
						CCAD.CustomerComplainActionDetailID
		FROM            dbo.ClientMaster CM WITH(NOLOCK)INNER JOIN
                         dbo.CustomerComplainRegister CCR WITH(NOLOCK) ON CM.ClientID = CCR.ClientID INNER JOIN
                         dbo.CustomerComplainActionDetail CCAD WITH(NOLOCK) ON CCR.CustomerComplainRegisterID = CCAD.CustomerComplainRegisterID
			Where CM.ClientID = @ClientID AND CCR.ClientID = @ClientID
				AND CCR.IsActive = 1
	END TRY       
		  BEGIN CATCH
			 EXEC dbo.uspErrorHandling 
		END CATCH;
END

GO

