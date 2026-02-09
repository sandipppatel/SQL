-- Create the stored procedure
CREATE PROCEDURE [Paging]
/*
	Author	: Nehal and Haresh and Nikita
	Created : 01-09-2015
	Description : Paging Over a View of Requirement Details...
	Parameters	: Exec Paging 1, 50
*/
(
  @Page int=1,
  @PageSize int=10
)
AS
SET NOCOUNT ON;
 
 SELECT RowID = ROW_NUMBER() OVER (ORDER BY ReqId), 
			 ReqId
			,ReqCode
			,CName
			,SName
			,ZCode
			,RequirementDuration		
			,BillRateFromClient
			,PayRateToCandidate
			,PayRateType
			,jttext
			,ClNmae
			,SearchString
			,UpdateClient
			--, TotalRows=Count(*) OVER()
 FROM Paging_v  WITH(NOLOCK)
ORDER BY ReqId
OFFSET ((@Page-1)*@PageSize) Rows
FETCH NEXT @PageSize Rows Only;



--SELECT TOP(@PageSize) * FROM 
--(
-- SELECT RowID = ROW_NUMBER() OVER (ORDER BY ReqId), 
--			 ReqId
--			,ReqCode
--			,CName
--			,SName
--			,ZCode
--			,RequirementDuration		
--			,BillRateFromClient
--			,PayRateToCandidate
--			,PayRateType
--			,jttext
--			,ClNmae
--			,SearchString
--			,UpdateClient
--			--, TotalRows=Count(*) OVER()
-- FROM Paging_v  WITH(NOLOCK)
--) 
--A WHERE A.RowID > ((@Page-1)*@PageSize)





SET NOCOUNT OFF

GO

