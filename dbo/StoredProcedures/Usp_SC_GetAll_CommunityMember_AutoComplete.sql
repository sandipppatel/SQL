
CREATE PROCEDURE [Usp_SC_GetAll_CommunityMember_AutoComplete]
-- ==========================================================================
-- Desc:      GetAll  CommunityMemberMaster for autocomplete
-- Auth:      Haresh Kyada
-- Date:      03 JAN 2023
-- EXEC       Usp_SC_GetAll_CommunityMember_AutoComplete 1189,'haresh'
-- ==========================================================================
@CommunityGroupID INT = 0
,@Email VARCHAR(50)= NULL
AS
    BEGIN
        SET NOCOUNT ON;
        BEGIN TRY
			
			IF(@email='')
				BEGIN
					SET @email=null
				END

			SELECT DISTINCT
				CM.CommunityMemberID
			   ,CM.Email
			   ,CMP.FirstName
			   ,CMP.LastName
			 FROM CommunityMemberMaster CM WITH (NOLOCK)
			 INNER  JOIN CommunityMemberProfile CMP WITH (NOLOCK)
				ON CM.CommunityMemberID = CMP.CommunityMemberID
			INNER JOIN CommunityMemberGroup CMT WITH (NOLOCK)
				ON CM.CommunityMemberID = CMT.CommunityMemberID
			WHERE ((@Email IS NOT NULL AND @Email <> '' AND Email LIKE @Email+'%')) 
				AND CMT.CommunityGroupID = @CommunityGroupID  AND CMT.IsActive=1
		END TRY
        BEGIN CATCH
            EXEC dbo.Usperrorhandling;
        END CATCH;

        SET NOCOUNT OFF;
    END;

GO

