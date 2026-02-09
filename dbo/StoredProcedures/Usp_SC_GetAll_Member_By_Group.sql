
CREATE PROCEDURE [Usp_SC_GetAll_Member_By_Group]
-- =============================================
-- Author		: Haresh Kyada
-- Create date	: 30 JAN 2023
-- Description	:	Get All Community Members by group
-- EXEC Usp_SC_GetAll_Member_By_Group 1266
-- =============================================
@CommunityGroupID AS INT = 0
,@InRole INT=0
,@IsActive BIT=1
,@SearchText VARCHAR(100)=NULL
,@PageNo INT=0
,@PageSize INT=0
AS
BEGIN
	SET NOCOUNT ON;
	BEGIN TRY
		IF(@InRole=4)
			BEGIN
				SET @IsActive=0
			END
		IF(@SearchText='')
			SET @SearchText=NULL

		IF (@PageSize = 0)
			BEGIN
				SELECT @PageSize = Count(0)
				FROM CommunityMemberGroup CGM WITH(NOLOCK) 
				INNER JOIN CommunityMemberMaster CMM WITH(NOLOCK) 
					ON CGM.CommunityMemberID =CMM.CommunityMemberID
				LEFT JOIN CommunityGroupMemberRoleTxn CGMR WITH(NOLOCK)
					ON CGMR.CommunityMemberID=CGM.CommunityMemberID 
						AND CGMR.CommunityGroupID=CGM.CommunityGroupID
				WHERE CGM.CommunityGroupID = @CommunityGroupID	
				AND(
					-- (@InRole=0 AND 1=1)	OR 
					(@InRole=1 AND CGMR.CommunityMemberID IS NOT NULL)
					OR (@InRole=2 AND 1=1)
					OR (@InRole=3 AND CGM.JoinedDate>=DATEADD(day,-10,getdate()))
					)
				AND CGM.IsActive=@IsActive
			END
		DECLARE @firstRecord INT

		SET @firstRecord = (@pageNo - 1) * @pageSize

		
		select CommunityMemberID,CommunityRoleID
		into #tmp
		FROM (
		SELECT CommunityMemberID,CommunityRoleID 
		FROM CommunityGroupMemberRoleTxn CGR WITH(NOLOCK)
				WHERE CGR.CommunityGroupID = @CommunityGroupID	AND ISNULL(CGR.MemberActionID,2)=2
					UNION SELECT CMR.CommunityMemberID,CommunityRoleID FROM CommunityMemberRoleTxn CMR WITH(NOLOCK)
					INNER JOIN CommunityMemberGroup CGM WITH(NOLOCK)
						ON CMR.CommunityMemberID=CGM.CommunityMemberID
					WHERE CGM.CommunityGroupID = @CommunityGroupID AND CMR.CommunityRoleID=6
				)tmp



        SELECT 
		   CGM.CommunityMemberID
		   ,CMM.Email
		   ,CMP.FirstName
		   ,CMP.LastName
		   ,groups.GroupName
		   ,CC.CommunityClientName
		   ,CMP.Location
		   ,CGM.JoinedDate
		   ,RoleName=ISNULL(Roles.RoleName,'Member')
		   ,JobTitleText=Title
		   ,CDM.CommunityDepartmentName 
		   ,CMD.CommunityDepartmentID AS DepartmentID

		   ,CFOM.ObjectFileName AS FileName
		   ,CFOM.ObjectFileType AS FileType
		   ,CFOM.ObjectFileExtension AS FileExtension
		   ,CFOM.ObjectFileContent AS FileContent

		    ,COUNT(0) over() AS TotalCount
		FROM CommunityMemberGroup CGM WITH(NOLOCK) 
		INNER JOIN CommunityGroupMaster groups WITH(NOLOCK)
			ON groups.CommunityGroupID=CGM.CommunityGroupID
		INNER JOIN CommunityClient CC WITH(NOLOCK)
			ON CC.CommunityClientID=groups.CommunityClientID
		INNER JOIN CommunityMemberMaster CMM WITH(NOLOCK) 
			ON CGM.CommunityMemberID =CMM.CommunityMemberID
		INNER JOIN CommunityMemberProfile CMP WITH(NOLOCK)
			ON CMP.CommunityMemberID=CMM.CommunityMemberID
		
		LEFT JOIN CommunityMemberDepartment CMD WITH(NOLOCK)
			ON CMD.CommunityMemberID = CMP.CommunityMemberID
		LEFT JOIN CommunityMemberDepartment CMDT WITH(NOLOCK)
			ON CMDT.CommunityMemberID = CMP.CommunityMemberID
		LEFT JOIN CommunityDepartmentMaster CDM WITH(NOLOCK)
			ON CDM.CommunityDepartmentID = CMDT.CommunityDepartmentID

		
		LEFT JOIN CommunityMemberProfilePic CMPP WITH (NOLOCK)
			ON CMPP.CommunityMemberProfileID = CMP.CommunityMemberProfileID AND ISNULL(PictureType,1)=1
		INNER  JOIN CommunityMemberActivation CMA WITH(NOLOCK)
			ON CMA.CommunityMemberID=CMM.CommunityMemberID
		LEFT JOIN CommunityFileObjectMaster CFOM WITH (NOLOCK)
			ON  CFOM.CommunityFileObjectID=CMPP.CommunityFileObjectID 
		LEFT JOIN (
			SELECT CommunityMemberID,  RoleName = STUFF(
						 (SELECT ',' + CRM.CommunityRoleText
 
						  FROM #tmp t1
						inner join CommunityRoleMaster CRM WITH(NOLOCK)
							ON CRM.CommunityRoleID=t1.CommunityRoleID
						  WHERE t1.CommunityMemberID = t2.CommunityMemberID
						  FOR XML PATH (''))
						 , 1, 1, '') from #tmp t2
			group by CommunityMemberID) Roles ON Roles.CommunityMemberID=CGM.CommunityMemberID
        WHERE CGM.CommunityGroupID = @CommunityGroupID	
			AND CGM.IsActive=@IsActive	 
			AND(
				-- (@InRole=0 AND 1=1)	OR 
				 (@InRole=1 AND CGM.CommunityMemberID IN(select CommunityMemberID FROM CommunityGroupMemberRoleTxn WITH(NOLOCK)
					WHERE CommunityGroupID = @CommunityGroupID and CommunityRoleID  in(1,14) AND ISNULL(MemberActionID,2)=2))  --admin and moderator))
				OR (@InRole=2 AND 1=1)
				OR (@InRole=5 AND CGM.CommunityMemberID NOT IN(select CommunityMemberID FROM CommunityGroupMemberRoleTxn WITH(NOLOCK)
					WHERE CommunityGroupID = @CommunityGroupID and CommunityRoleID  in(1,14) AND ISNULL(MemberActionID,2)=2))--not admin and moderator))
				OR (@InRole=3 AND CGM.JoinedDate>=DATEADD(day,-10,getdate()))
				OR (@InRole=4 AND CMA.IsActive=0)
			)
			AND ((@SearchText IS NOT NULL AND CMP.FirstName like '%'+@SearchText+'')
				OR(@SearchText IS NULL AND 1=1))
		
		ORDER BY CGM.JoinedDate DESC OFFSET @firstRecord ROWS

		FETCH NEXT @pageSize ROWS ONLY
		OPTION (RECOMPILE);
		
		drop table #tmp


	END TRY
	BEGIN CATCH
		EXEC uspErrorHandling;
	END CATCH;
	SET NOCOUNT OFF;
END

GO

