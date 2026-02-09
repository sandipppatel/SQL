
CREATE PROCEDURE [usp_Get_CustomerComplainRegister]
-- =============================================
-- Author		: Sandip Patel
-- Create date	: 13-10-2016
-- Description	: Get Single Record of dbo.CustomerComplainRegister
-- Parameters	: Exec [usp_Get_CustomerComplainRegister] @CustomerComplainRegisterID=1
-- =============================================
 -- Parameters for CustomerComplainRegister Table
 @CustomerComplainRegisterID int =0 
AS
BEGIN
	BEGIN TRY
	SET NOCOUNT ON;

  		SELECT		CCR.CustomerComplainRegisterID,
						CCR.ClientID,
						CM.ClientName, 
						CCR.Complain, 
						CCR.ComplainDate, 
                        CCAD.RootCauseAnalysis, 
						CCAD.CorrectiveAction, 
                        CCAD.DateOfCorrectiveAction, 
						CCAD.PreventativeAction, 
                        CCAD.DateOfPreventativeAction,
						CCAD.CustomerComplainActionDetailID,
						CCSM.CustomerComplainStatusID,						
						CCR.DepartmentType,
						CCR.CategoryType,
						CCR.ValueType,
						CCR.ProbabilityType,
						CCR.ImpactType
		FROM            dbo.ClientMaster CM WITH(NOLOCK)INNER JOIN
                         dbo.CustomerComplainRegister CCR WITH(NOLOCK) ON CM.ClientID = CCR.ClientID INNER JOIN
                         dbo.CustomerComplainActionDetail CCAD WITH(NOLOCK) ON CCR.CustomerComplainRegisterID = CCAD.CustomerComplainRegisterID INNER JOIN
						 dbo.CustomerComplainStatusMaster CCSM WITH(NOLOCK) ON CCSM.CustomerComplainStatusID = CCAD.CustomerComplainStatusID
			Where CCR.CustomerComplainRegisterID = @CustomerComplainRegisterID
				AND CCR.IsActive = 1
			
	END TRY       
		  BEGIN CATCH
			 EXEC dbo.uspErrorHandling 
		END CATCH;
END

GO

