
CREATE PROCEDURE [Usp_SC_GetAll_ContactUsReason]
-- =============================================
-- Author:		Sunil
-- Create date: 17th March 2022
-- Description: Get all ContactUs Reason list
-- EXEC Usp_SC_GetAll_ContactUsReason
-- =============================================
@CompanyUserTypeID INT = 0
AS
BEGIN
SET NOCOUNT ON;
	BEGIN TRY
	  SELECT 
		  [ContactUsReasonID],
		  [ReasonText]
	  FROM [ContactUsReason] WITH(NOLOCK)
	  WHERE ((@CompanyUserTypeID = 0 AND 1 = 1) OR (CompanyUserTypeID = @CompanyUserTypeID))
	END TRY
	BEGIN CATCH	    
	    EXEC uspErrorHandling;
	END CATCH;
SET NOCOUNT OFF;
END

GO

