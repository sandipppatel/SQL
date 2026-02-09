CREATE PROCEDURE [Beta_usp_GetAll_Notification_Birthday]
-- ===============================================
-- Author		: Sweta Rana
-- Create date	: 2-2-2020
-- Description	: Get all notification for birthday
-- ================================================
@CompanyID TINYINT = 1,
@PageNo INT = 1,
@PageSize INT = 10
AS
BEGIN
	BEGIN TRY	
	
	DECLARE @FirstRec INT 
	SELECT @FirstRec = (@PageNo - 1) * @PageSize

	SELECT CandidateID,
	CandidateName=ISNULL(FirstName,'')+''+ISNULL(LastName,''),
	Birthdate as CandidateBirthdate,
	COUNT(0) over() as TotalCount
	FROM CandidateMaster CM WITH(NOLOCK)
	WHERE MONTH(CAST(CM.Birthdate as DATETIME))= MONTH(CAST(GETDATE() AS DATETIME)) AND DAY(CAST(CM.Birthdate as DATETIME))= DAY(CAST(GETDATE() AS DATETIME))
	Order By CandidateName ASC
	OFFSET @FirstRec ROWS  FETCH  NEXT @PageSize Rows ONLY OPTION(RECOMPILE);
END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

