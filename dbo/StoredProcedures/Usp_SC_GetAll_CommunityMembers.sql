
CREATE PROCEDURE [Usp_SC_GetAll_CommunityMembers]
-- ==========================================================================
-- Desc:      GetAll  community members
-- Auth:      vishakha thorave
-- Date:      24 Jan 2022
-- EXEC       Usp_SC_GetAll_CommunityMembers '5'
-- ==========================================================================
@ClientID INT = 0
AS
    BEGIN
        SET NOCOUNT ON;
        BEGIN TRY
       BEGIN

   --SELECT cm.userID as CommunityMemberID,
                        
   --                     userEmail AS CommunityEmail
   --                     ,DisplayuserName as CandidateName
			--			,ClientName
   --                 FROM usermaster CM WITH (NOLOCK)
   --                 INNER JOIN clientusertxn CMT WITH (NOLOCK) ON CMT.UserID = CM.userID
   --                 inner join ClientMAster cc on cc.ClientID=CMt.ClientID
			--        WHERE CMT.ClientID = @ClientID 
       
                BEGIN
                    SELECT CM.CommunityMemberID,
                        CC.CommunityClientName,
					    Client.ClientName,
                        CM.Email AS CommunityEmail,
                       -- ISNULL(CM.JSEmail, Cand.Email) AS CandidateMasterEmail,
                       -- CONCAT(Cand.FirstName, ISNULL(' '+Cand.LastName, '')) AS CandidateName
						CONCAT(mp.FirstName, ISNULL(' '+mp.LastName, '')) AS CandidateName		
                    FROM CommunityMemberMaster CM WITH (NOLOCK)
                    INNER JOIN CommunityClientMemberTxn CMT WITH (NOLOCK) ON CMT.CommunityMemberID = CM.CommunityMemberID
                    INNER JOIN CommunityClient CC WITH (NOLOCK) ON CC.CommunityClientID = CMT.CommunityClientID
					INNER JOIN ClientMaster Client WITH (NOLOCK) ON Client.ClientID = CC.ClientID
				    inner join CommunityMemberProfile MP on MP.CommunityMemberID =CM.CommunityMemberID 
				    --LEFT JOIN CandidateCommunityMappingTxn CCMT WITH (NOLOCK) ON CCMT.CommunityMemberID = CM.CommunityMemberID
                    --LEFT JOIN CandidateMaster Cand WITH (NOLOCK) ON Cand.CandidateID = CCMT.CandidateID                                    
			        WHERE cc.ClientID=@ClientID AND (CommunityMemberTypeID = 2 
					OR CommunityMemberTypeID = 1)
			        ORDER BY CAST(CM.RegisteredDate AS DATE) DESC;
                END;    
    END;
        END TRY
        BEGIN CATCH
            EXEC dbo.Usperrorhandling;
        END CATCH;

        SET NOCOUNT OFF;
    END;

GO

