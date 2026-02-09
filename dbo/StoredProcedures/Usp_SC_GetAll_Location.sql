
CREATE PROCEDURE [Usp_SC_GetAll_Location] 
-- =============================================
-- Author:		Anthony Mallgren
-- Create date: 02/19/2021
-- Description:	Returns states and countries.
-- =============================================

	-- Add the parameters for the stored procedure here

AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
	SET NOCOUNT ON;

    -- Insert statements for procedure here
	
	SELECT [Type] = 'State', StateID AS LocationID, StateName AS [Name], StateShortName, cm.CountryID, CountryShortName FROM StateMaster sm WITH (NOLOCK)
	JOIN CountryMaster cm WITH (NOLOCK) ON sm.CountryID = cm.CountryID
	UNION
	SELECT [Type] = 'Country', CountryID, CountryName, NULL, CountryID, CountryShortName FROM CountryMaster WITH (NOLOCK)
	ORDER BY CountryShortName, [Type], StateName


END

GO

