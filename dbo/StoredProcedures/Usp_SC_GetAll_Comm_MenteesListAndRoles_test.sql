
CREATE PROCEDURE [Usp_SC_GetAll_Comm_MenteesListAndRoles_test]
-- =============================================
-- Author:		Aravindhan
-- Create date: 07-Mar-2023
-- Description:	Get All mentees list and roles
-- EXEC Usp_SC_GetAll_Comm_MenteesListAndRoles 1272,3760

-- =============================================
@CommunityGroupID AS INT = 0
,@CommunityClientID AS INT = 0
AS
BEGIN
SET NOCOUNT ON;
	BEGIN TRY

	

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
		  ,MenberRoles=ISNULL(Roles.RoleName,'Member')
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
			SELECT CommunityMemberID,  
					RoleName = STUFF(
						 (
						 SELECT ',' + CRM.CommunityRoleText  FROM #tmp t1						
							inner join CommunityRoleMaster CRM WITH(NOLOCK) ON CRM.CommunityRoleID=t1.CommunityRoleID		
												
						  WHERE t1.CommunityMemberID = t2.CommunityMemberID
						  FOR XML PATH (''))
						 , 1, 1, '') from #tmp t2

			group by CommunityMemberID) Roles			
			 ON Roles.CommunityMemberID=CMM.CommunityMemberID		
			  WHERE CCMT.CommunityClientID = @CommunityClientID	

			  AND (@CommunityGroupID>0 AND CMM.CommunityMemberID IN(SELECT CommunityMemberID FROM CommunityMemberGroup WITH(NOLOCK)
					WHERE CommunityGroupID =@CommunityGroupID))

			drop table #tmp


	--		Declare @CommunityRoleID INT = 5;		 
	--	SELECT 

	--	 CGMRTxn.CommunityMemberID,
	--	 CMP.FirstName,
	--	 CGMRTxn.CommunityGroupID    
	--	 ,CMG.JoinedDate
	--	 ,(select count(CommunityMemberGroupID)  from CommunityMemberGroup MG WITH(NOLOCK)
	--				 where MG.CommunityGroupID = CGM.CommunityGroupID And IsActive = 1) MemberCount	
					 
	--	    ,MenberRoles = (SELECT STUFF((SELECT  DISTINCT ','+ LTRIM(RTRIM(CRM.CommunityRoleText))
		   
	--		FROM CommunityGroupMemberRoleTxn cgmr
	--			LEFT JOIN CommunityMemberGroup cmg
	--				ON cmg.CommunityGroupID = cgmr.CommunityGroupID
	--				AND cmg.CommunityMemberID=cgmr.CommunityMemberID
	--			LEFT JOIN CommunityRoleMaster CRM
	--			on CRM.CommunityRoleID = cgmr.CommunityRoleID
	--			WHERE  cgmr.CommunityGroupID = CGM.CommunityGroupID AND CMG.CommunityMemberID = @CommunityMemberID  AND ISNULL(cgmr.MemberActionID,2)=2
	--			FOR XML PATH('')), 1, 1, '') )
							 	
	--	  from CommunityGroupMemberRoleTxn CGMRTxn
 --   left join CommunityMemberGroup CMG 
 --       ON CMG.CommunityMemberID = CGMRTxn.CommunityMemberID
 --   left join CommunityMemberProfile CMP 
 --       ON CMP.CommunityMemberID = CGMRTxn.CommunityMemberID
	--left join CommunityGroupMaster CGM
	--	ON CGM.CommunityGroupID = CGMRTxn.CommunityGroupID
 --   where CGMRTxn.CommunityRoleID = @CommunityRoleID 
 --       AND CGMRTxn.CommunityMemberID = @CommunityMemberID  
 --       AND  CGMRTxn.CommunityGroupID = @CommunityGroupID

	
	END TRY
	BEGIN CATCH	  
	    EXEC uspErrorHandling;
	END CATCH;
SET NOCOUNT OFF;
END

GO

