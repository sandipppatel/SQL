
CREATE PROCEDURE [Beta_usp_Get_ViewMaster]
	-- =============================================
	-- Author		: Haresh Kyada
	-- Create date	: 05/08/2018
	-- Description	: ActionMaster for individual @ViewID
	--Parameters	: Exec [Usp_Get_ViewMaster] @ViewID=1	
	-- =============================================
	@CompanyID tinyint=1
	,@virtualPath varchar(500) = NULL
	,@ViewID INT=0	
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;
		IF @ViewID IS NULL OR @ViewID=0
			BEGIN
				SELECT * FROM ViewMaster WHERE ViewPath= @virtualPath AND CompanyID=@CompanyID
			END
		ELSE 
			BEGIN
				SELECT * FROM ViewMaster WHERE ViewID=@ViewID AND CompanyID=@CompanyID
			END
		
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

