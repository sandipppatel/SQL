
CREATE PROCEDURE [Usp_SC_GetAll_Community_Member]
-- =============================================
-- Author		: Haresh Kyada
-- Create date	: 30 JAN 2023
-- Description	:	Get All Community Members 
-- EXEC Usp_SC_GetAll_Community_Member 3756,1223,0,1,'',1,10
-- EXEC Usp_SC_GetAll_Community_Member 3756,0,5,1,'',1,20
-- =============================================
@CommunityClientID AS INT = 0
,@CommunityGroupID INT=0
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
				SELECT @PageSize =20
			END
		DECLARE @firstRecord INT

		SET @firstRecord = (@pageNo - 1) * @pageSize

		
		select CommunityMemberID,CommunityRoleID
		into #tmp
		FROM (
		SELECT CGR.CommunityMemberID,CommunityRoleID 
		FROM CommunityMemberRoleTxn CGR WITH(NOLOCK)
			INNER JOIN CommunityClientMemberTxn CCMT WITH(NOLOCK)
			ON CGR.CommunityMemberID=CCMT.CommunityMemberID		
				WHERE CCMT.CommunityClientID = @CommunityClientID	
		)tmp

        SELECT 
		   CMM.CommunityMemberID
		   ,CMM.Email
		   ,CMP.FirstName
		   ,CMP.LastName	  
		   ,CMP.Location
		   , CMM.RegisteredDate as JoinedDate
		   ,RoleName=ISNULL(Roles.RoleName,'Member')
		   ,CDM.CommunityDepartmentName 
		   ,CMD.CommunityDepartmentID AS DepartmentID

		   ,JobTitleText=Title
		   ,CommunityClientName	   
		   ,CMA.IsActive
		   ,CFOM.ObjectFileName AS FileName
		   ,CFOM.ObjectFileType AS FileType
		   ,CFOM.ObjectFileExtension AS FileExtension
		   ,CFOM.ObjectFileContent AS FileContent
		    ,COUNT(0) over() AS TotalCount
		FROM CommunityMemberMaster CMM WITH(NOLOCK) 
		INNER JOIN CommunityClientMemberTxn CCMT WITH(NOLOCK)
			ON CCMT.CommunityMemberID=CMM.CommunityMemberID	
		INNER JOIN CommunityClient CC WITH(NOLOCK)
			ON CC.CommunityClientID=CCMT.CommunityClientID		
		INNER JOIN CommunityMemberProfile CMP WITH(NOLOCK)
			ON CMP.CommunityMemberID=CMM.CommunityMemberID
		
		LEFT JOIN CommunityMemberDepartment CMD WITH(NOLOCK)
			ON CMD.CommunityMemberID = CMM.CommunityMemberID
		LEFT JOIN CommunityMemberDepartment CMDT WITH(NOLOCK)
			ON CMDT.CommunityMemberID = CMM.CommunityMemberID
		LEFT JOIN CommunityDepartmentMaster CDM WITH(NOLOCK)
			ON CDM.CommunityDepartmentID = CMDT.CommunityDepartmentID

		LEFT JOIN CommunityMemberProfilePic CMPP WITH (NOLOCK)
			ON CMPP.CommunityMemberProfileID = CMP.CommunityMemberProfileID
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
			group by CommunityMemberID) Roles ON Roles.CommunityMemberID=CMM.CommunityMemberID
        WHERE CCMT.CommunityClientID = @CommunityClientID	
			AND ((@CommunityGroupID>0 AND CMM.CommunityMemberID IN(SELECT CommunityMemberID FROM CommunityMemberGroup WITH(NOLOCK)
					WHERE CommunityGroupID =@CommunityGroupID))
				OR(@CommunityGroupID=0 AND 1=1))--member by group
			AND(
				-- (@InRole=0 AND 1=1)	OR 
				 (@InRole=1 AND CMM.CommunityMemberID IN(select CommunityMemberID FROM CommunityMemberRoleTxn WITH(NOLOCK)
					WHERE CommunityRoleID  IN(1,14) AND ISNULL(MemberActionID,2)=2 ))--admin and moderator))
				OR (@InRole=2 AND 1=1)
				OR (@InRole=5 AND CMM.CommunityMemberID NOT IN(SELECT CommunityMemberID FROM CommunityMemberRoleTxn WITH(NOLOCK)
					WHERE CommunityRoleID  in(1,14) AND ISNULL(MemberActionID,2)=2   ))--not admin and moderator))
				--OR (@InRole=3 AND CGM.JoinedDate>=DATEADD(day,-10,getdate()))
				OR ( @InRole=4 AND CMA.IsActive=0 ) 
				OR (@InRole=0 AND 1=1)
			)
			AND ( (@InRole=4 AND CMA.IsActive=0 ) OR (@InRole<>4 AND CMA.IsActive=1 ))
			AND ((@SearchText IS NOT NULL AND CMP.FirstName like '%'+@SearchText+'')
				OR(@SearchText IS NULL AND 1=1))
		
		ORDER BY CMM.RegisteredDate DESC OFFSET @firstRecord ROWS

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

