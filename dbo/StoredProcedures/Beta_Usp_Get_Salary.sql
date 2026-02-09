
CREATE PROCEDURE [Beta_Usp_Get_Salary]
	-- =============================================
	-- Author: Shailesh Desai
	-- Create date	:04-May-2020
	-- Description	: Salary data based on year and month
	-- Parameters	: Exec [Beta_Usp_Get_Salary] 1,2
	-- =============================================
	@year INT = 0,	
	@role INT = 0,	
	@CompanyID TINYINT=0
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;
		IF @year <> 0
		  BEGIN
			Select SalaryID, Amount FROM RoleWiseSalaryMaster WITH (NOLOCK)			 	
			WHERE Year = @year	 AND RoleID = @role			
				AND CompanyID=@CompanyID
		  END
		  
	END TRY

	BEGIN CATCH
		EXEC dbo.uspErrorHandling
	END CATCH;
END

GO

