


CREATE PROCEDURE [usp_GetAll_RCICandidate]
-- =============================================
-- Author		: Nikita Shah
-- Create date	: 12-01-2016
-- Description	: Get All Record of dbo.RCICandidate
--Parameters	: Exec [usp_GetAll_RCICandidate] @RequirementId=20434
		
-- =============================================
  @PageNo int=1
 ,@PageSize int=0 
 ,@OrderBy varchar(100)=N'RCICandidateID'
 ,@SortBy bit=0--desc=0 ,Asc=1
  ,@RequirementId int=0
AS
BEGIN
	BEGIN TRY
	SET NOCOUNT ON;
		IF(@PageSize=0)
			BEGIN
				SELECT @PageSize=Count(0) 
				FROM RCICandidate
			END
		

		DECLARE @firstRecord INT
		SET @firstRecord = (@PageNo - 1) * @PageSize 
		
		

  		SELECT rcic.RCICandidateID
			  ,rcic.Email
			  ,rcic.FileType
			  ,rcic.FileExtension
			  ,rcic.FileName
			  ,COUNT(0) over() as TotalCount
	   FROM RCICandidateTxn rcictxn WITH(NOLOCK) 
			LEFT OUTER JOIN RCICandidate rcic WITH(NOLOCK) 
			ON rcic.RCICandidateID=rcictxn.RCICandidateID
	   WHERE rcictxn.RequirementID=@RequirementID				
	   ORDER BY
					CASE WHEN @OrderBy = 'RCICandidateID' and @SortBy=1 THEN rcic.RCICandidateID
						END ASC,
					CASE WHEN @OrderBy = 'RCICandidateID' and @SortBy=0 THEN rcic.RCICandidateID
						END DESC		
		Offset @firstRecord ROWS
			FETCH NEXT @pageSize ROWS only 
		OPTION (RECOMPILE);
	END TRY       
		  BEGIN CATCH
			 EXEC dbo.uspErrorHandling 
		END CATCH;
END

GO

