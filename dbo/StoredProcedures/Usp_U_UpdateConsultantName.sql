


CREATE PROCEDURE [Usp_U_UpdateConsultantName] 
/*
	Author		:	Shailesh Desai 
	Update date	:	08-Mar-2018
	Description	:	Update Records of Employment Master......
 	Parameters	:	Exec [Usp_U_UpdateConsultantName] null,null
*/
	@EMPName varchar(50) = Null,
	@PCName varchar(50) = Null,
	@CanID	int = 0
	
AS
BEGIN
	BEGIN TRY
		--SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED
		SET NOCOUNT ON

		UPDATE EmploymentMaster 
		SET EmployeeName = @EMPName
			,PayrollConsultantName = @PCName
		where CandidateID = @CanID		

		SET NOCOUNT OFF
	END TRY

	BEGIN CATCH
		EXEC uspErrorHandling
	END CATCH;
END

GO

