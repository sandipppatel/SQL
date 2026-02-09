
CREATE PROCEDURE [Usp_SC_Community_GetAll_BlockMember_By_MemberID]
-- ==========================================================================
-- Desc:      Get All Community  block member list for individual member
-- Auth:      Haresh Kyada
-- Date:      13 JAN 2023
-- EXEC Usp_SC_Community_GetAll_BlockMember_By_MemberID 5946
-- ==========================================================================
@CommunityMemberID INT=0
AS
    BEGIN
        BEGIN TRY
			SET NOCOUNT ON;
			SELECT CMBMT.CommunityMemberBlockedMemberTxnID
				,CMM.Email
				,CMP.FirstName
				,CMP.MiddleName
				,CMP.LastName
				,CMP.Title		
				,CommunityJobTitleName=Title
				--,CJTM.CommunityJobTitleName
				,CDM.CommunityDepartmentName
				,CC.CommunityClientName		
				,CC.CommunityClientID	
				,CMM.CommunityMemberID		
				,CMMADD.CityName
				,CMMADD.StateShortName
				,CMMADD.ZIPCode
				,CMMADD.CountryShortName
				,CMPP.CommunityFileObjectID	
				,CFOM.ObjectFileName AS FileName
			    ,CFOM.ObjectFileType AS FileType
			    ,CFOM.ObjectFileExtension AS FileExtension
			    ,CFOM.ObjectFileContent AS FileContent				
			FROM CommunityMemberBlockedMemberTxn CMBMT WITH(NOLOCK) 			
			INNER JOIN CommunityMemberMaster CMM WITH(NOLOCK)
				ON CMBMT.BlockCommunityMemberID=CMM.CommunityMemberID
			INNER JOIN CommunityClientMemberTxn CCMT WITH(NOLOCK)
				ON CCMT.CommunityMemberID=CMM.CommunityMemberID
			INNER JOIN CommunityClient CC WITH(NOLOCK)
				ON CC.CommunityClientID=CCMT.CommunityClientID
			INNER JOIN CommunityMemberProfile CMP  WITH(NOLOCK) 
				ON  CMP.CommunityMemberID = CMM.CommunityMemberID
			LEFT JOIN CommunityMemberJobTitle CMJT WITH(NOLOCK)
				ON 	CMJT.CommunityMemberID = CMM.CommunityMemberID
			LEFT JOIN CommunityJobTitleMaster CJTM WITH(NOLOCK)
				ON CJTM.CommunityJobTitleID=CMJT.CommunityJobTitleID	
			LEFT JOIN CommunityMemberDepartment CMD WITH(NOLOCK)
				ON  CMD.CommunityMemberID=CMM.CommunityMemberID	
			LEFT JOIN CommunityDepartmentMaster CDM WITH(NOLOCK)
				ON CDM.CommunityDepartmentID=CMD.CommunityDepartmentID
			LEFT JOIN CommunityMemberLocation CML WITH(NOLOCK)
				ON CML.CommunityMemberID=CMM.CommunityMemberID
			LEFT JOIN vw_SC_ZIPCodeMasterDetail CMMADD WITH(NOLOCK)
				ON CMMADD.ZIPCodeID=CML.ZIPCodeID
			LEFT JOIN CommunityMemberProfilePic CMPP WITH(NOLOCK)
				ON CMPP.CommunityMemberProfileID=CMP.CommunityMemberProfileID
					AND CMPP.PictureType=1
			LEFT JOIN CommunityFileObjectMaster CFOM WITH (NOLOCK)
				ON  CFOM.CommunityFileObjectID=CMPP.CommunityFileObjectID 
			WHERE CMBMT.CommunityMemberID=@CommunityMemberID
            SET NOCOUNT OFF;
        END TRY
        BEGIN CATCH
            EXEC dbo.Usperrorhandling;
        END CATCH;        
    END;

GO

