
CREATE PROCEDURE [Usp_SC_Community_GetAll_CommunityGroupMaster]
-- ==========================================================================
-- Desc:      Get All Community Group based on client
-- Auth:      Haresh Kyada
-- Date:      13 DEC 2022
-- ==========================================================================
@PageNo INT=0
,@PageSize INT=0
,@ClientID INT =NULL
,@SearchText VARCHAR(100)=NULL
,@OrderBy VARCHAR(20) = 'GroupName'
,@SortBy BIT = 0 --Asc=0 ,desc=1

AS
    BEGIN
        BEGIN TRY
			SET NOCOUNT ON;
			DECLARE @firstRecord INT;	
			IF @PageSize IS NULL
				BEGIN
					SET @PageSize = 20;
				END;
			SET @firstRecord = (@PageNo - 1) * @PageSize;

			SELECT 
				CC.CommunityClientName
				,GroupName
				,Createddate
				,GroupDescription
				,GroupIcon
				,GroupTag
				,GroupImage
				,FileName
				,FileExtension
				,FileType
				,MemberCount
				,TotalCount=COUNT(0) OVER()
			FROM CommunityGroupMaster CGM WITH(NOLOCK)
			INNER JOIN CommunityGroupConfiguration CGC WITH(NOLOCK)
				ON CGC.CommunityGroupID=CGM.CommunityGroupID
			INNER JOIN CommunityClient CC WITH(NOLOCK) 
				ON CC.CommunityClientID=CGM.CommunityClientID			
			LEFT JOIN (
					SELECT COUNT(0) as MemberCount,CommunityGroupID
					FROM CommunityMemberGroup WITH(NOLOCK)
					GROUP BY CommunityGroupID
				)Membes ON Membes.CommunityGroupID=CGM.CommunityGroupID

			WHERE -- CC.ClientID=@ClientID	AND
			((@SearchText IS NULL AND 1=1)
				OR(@SearchText IS NOT NULL AND (GroupName like '%'+@SearchText+'%') OR GroupDescription like '%'+@SearchText+'%'))
			 ORDER BY   CASE 
				WHEN @OrderBy = 'GroupName'
					AND @SortBy = 0
					THEN GroupName
				END ASC
			,CASE 
				WHEN @OrderBy = 'GroupName'
					AND @SortBy = 1
					THEN GroupName
				END DESC 
			 ,CASE 
				WHEN @OrderBy = 'Createddate'
					AND @SortBy = 0
					THEN CGM.Createddate
				END ASC
			,CASE 
				WHEN @OrderBy = 'Createddate'
					AND @SortBy = 1
					THEN CGM.Createddate
				END DESC 			
			Offset @firstRecord rows
			FETCH NEXT @pageSize rows ONLY
            SET NOCOUNT OFF;
        END TRY
        BEGIN CATCH
            EXEC dbo.Usperrorhandling;
        END CATCH;        
    END;

GO

