
CREATE PROCEDURE [Beta_usp_Get_NoisyWordMaster]
	-- =============================================
	-- Author		: Haresh Kyada
	-- Create date	: 19-04-2018
	-- Description	: NoisyWordMaster for individual words
	--Parameters	: Exec [Usp_Get_NoisyWordMaster] @ActionID=1	
	-- =============================================
	@CompanyID TINYINT = 0
	,@NoisyWordID INT = 0
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;
		SELECT NoisyWordID
			,NoisyWordText
			,um.DisplayUserName			
		FROM NoisyWordMaster NW WITH (NOLOCK)
			INNER JOIN UserMaster UM WITH (NOLOCK)
				ON UM.UserID=NW.CreatedBy
		WHERE NoisyWordID= @NoisyWordID AND NW.CompanyID=@CompanyID
		OPTION (RECOMPILE);
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

