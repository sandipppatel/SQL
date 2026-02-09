

CREATE PROCEDURE [Beta_usp_Is_RequirementExist]
	-- =============================================
	-- Author: HARESH KYADA
	-- Create date	: 10/05/2017
	-- Description	: get RequirementExist for check remote validation
	-- Parameters	: Exec [Usp_Is_RequirementExist] @Re=1
	-- =============================================
	@RequirementID	INT=0
	,@RequirementCode VARCHAR(150)= NULL
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;
			SELECT RequirementID FROM RequirementMaster WITH(NOLOCK)
				WHERE	UPPER(LTRIM(RTRIM(RequirementCode)))=UPPER(LTRIM(RTRIM(@RequirementCode))) 
						AND RequirementID<>@RequirementID
			
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling		
	END CATCH;
END

GO

