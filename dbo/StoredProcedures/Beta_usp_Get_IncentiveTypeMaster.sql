


CREATE PROCEDURE [Beta_usp_Get_IncentiveTypeMaster]
	-- =============================================
	-- Author		: Haresh Kyada
	-- Create date	: 09-09-2019
	-- Description	: IncentiveTypeMaster for individual 
	--Parameters	: Exec [Beta_usp_Get_IncentiveTypeMaster] @IncentiveTypeID=1
	-- =============================================
@CompanyID tinyint=1
,@IncentiveTypeID INT = 0
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;
		SELECT IncentiveTypeID
			,IncentiveTypeText
		FROM IncentiveTypeMaster WITH (NOLOCK)
		WHERE CompanyID=@CompanyID
			AND	 IncentiveTypeID = @IncentiveTypeID
		OPTION (RECOMPILE);
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

