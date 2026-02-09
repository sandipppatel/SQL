CREATE PROCEDURE [usp_Candidate_BackgroundCheck] 
/*
Author		:	Nikita
Created ON.	:	14/12/2015
Description :	Candidate BackgroundCheck files for individual candidate
Parameter	:	exec [usp_Candidate_BackgroundCheck] 
				@PageNo = 1,
				@PageSize = 50,
				@CandidateID=860538
exec [usp_Candidate_BackgroundCheck] 
				@CandidateBackGroundCheckID=76273
  
*/
	@PageNo INT = 1
	,@PageSize INT = 10
	,@CandidateID INT = 0
	,@CandidateBackGroundCheckID INT = 0
AS

BEGIN
  BEGIN TRY
    SET NOCOUNT ON
		
		IF(@CandidateID<>0)
		BEGIN
			
			DECLARE @firstRecord INT
			
			SET @firstRecord = (@pageNo - 1) * @pageSize

			Select cbg.CandidateBackGroundCheckID
			   ,cbg.FileName
			   ,cbg.CreatedDate
			   ,rm.RequirementCode
			   ,rm.RequirementID
			   ,COUNT(cbg.CandidateBackGroundCheckID) over() AS TotalCount
			from CandidateBackGroundCheck cbg WITH(NOLOCK)
			    inner join ProspectiveTXN ptxn WITH(NOLOCK) on ptxn.ProspectiveID=cbg.ProspectiveID
			    inner join MultipleSelection ms WITH(NOLOCK) on ptxn.MultipleSelectionID=ms.MultipleSelectionID
			    inner join Selection s WITH(NOLOCK) on s.SelectionID=ms.SelectionID
			    inner join RequirementMaster rm WITH(NOLOCK) on s.RequirementID=rm.RequirementID
			 where cbg.CandidateID=@CandidateID
			 ORDER BY cbg.CandidateBackGroundCheckID ASC Offset @firstRecord rows
			 FETCH NEXT @pageSize rows ONLY;
		END
		IF(@CandidateBackGroundCheckID<>0)
		BEGIN
				Select CandidateBackGroundCheckID
					  ,CandidateID
					  ,BackGroundCheckDocument
					  ,FileName
					  ,FileExtension
					  ,FileType
					  ,CreatedDate
					  ,ProspectiveID
				from CandidateBackGroundCheck 
					WHERE CandidateBackGroundCheckID = @CandidateBackGroundCheckID
		END
  END TRY
  BEGIN CATCH
    EXEC uspErrorHandling
  END CATCH;
END

GO

