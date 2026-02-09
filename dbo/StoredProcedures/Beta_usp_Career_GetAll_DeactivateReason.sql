

CREATE PROCEDURE [Beta_usp_Career_GetAll_DeactivateReason]
	-- =============================================
	-- Author		: Srishti Gaur
	-- Create date	: 24-Aug-2023	
	-- Description	: Get All Record of dbo.DeactivateReasonMaster
	-- Parameters	: Exec [Beta_usp_Career_GetAll_DeactivateReason] 
	/*Parameters will pass soon*/
	-- =============================================
	-- Parameters for CountryMaster Table
	
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		SELECT DeactivateReasonID,
	DeactivateReason,
	IsActive,
	CompanyID
			,COUNT(0) OVER () AS TotalCount
		FROM dbo.DeactivateReasonMaster WITH (NOLOCK)
		WHERE IsActive = 1
		ORDER BY DeactivateReason ASC			

		
	END TRY

	BEGIN CATCH
		EXEC dbo.uspErrorHandling
	END CATCH;
END

GO

