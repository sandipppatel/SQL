


CREATE PROCEDURE [Usp_SC_CaseManagement_GetEntityByCode] 
	@ClientID INT,
	@Code varchar(50)
AS
BEGIN
	BEGIN TRY
		-- SET NOCOUNT ON added to prevent extra result sets from
		-- interfering with SELECT statements.
		SET NOCOUNT ON;
		SELECT 
				* 
			FROM CaseManagementMasterList WITH(NOLOCK)
			WHERE Name = 'Entity' AND ClientID = @ClientID AND Code = @Code
				AND CaseManagementMasterList.IsActive = 1

	END TRY
    BEGIN CATCH
		EXEC uspErrorHandling
	END CATCH
END

GO

