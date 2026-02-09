

CREATE VIEW [dbo].[vw_UclaCompanyID]
-- =============================================
-- Author:      Brett Wertz
-- Create date: Mar 18 2022
-- Description: A temporary view for getting the CompanyID for UCLA.
--   This is a temporary fix for the fact that candidates under the UCLA organization
--   should not be seen by recruiters.
-- =============================================
AS
	SELECT CompanyID 
	FROM CompanyMaster WITH (NOLOCK)
	WHERE CompanyName = 'UCLA';

GO

