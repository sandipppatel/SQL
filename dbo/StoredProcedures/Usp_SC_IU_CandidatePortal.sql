CREATE PROCEDURE[dbo].[Usp_SC_IU_CandidatePortal]
-- =============================================
-- Author		: Vaibhavi Raval
-- Create date	: 30/5/2018
-- Description	: Insert or update CandidatePortal
-- Parameters	: Exec [usp_IU_CandidatePortal] 1021,N'ViaQuest',519
-- =============================================
@PortalNameID INT = 0,
@CandidateID  INT = 0
AS
     BEGIN
         BEGIN TRY
             SET NOCOUNT ON;
			 IF @PortalNameID is null or @PortalNameID = 0 
			 BEGIN
				SET @PortalNameID = 10
			 END
			 
			 DECLARE @PortalName Varchar(100) = ''

			 SELECT @PortalName = PortalNameText from PortalNameMaster WITH(NOLOCK) Where PortalNameId = @PortalNameID


             IF(@PortalNameID <> 0
                AND @CandidateID <> 0)
                 BEGIN
                     IF(NOT EXISTS
                       (
                           SELECT 1
                           FROM CandidatePortal
                           WHERE CandidateID = @CandidateID
                       ))
                         BEGIN
                             INSERT INTO CandidatePortal
                             (PortalName,
                              CandidateID,
                              CreatedDate,
                              PortalNameID
                             )
                             VALUES
                             (@PortalName,
                              @CandidateID,
                              GETDATE(),
                              @PortalNameID
                             );
                             UPDATE CandidateMaster
                               SET
                                   CompanyID = @PortalNameID
                             WHERE CandidateID = @CandidateID;
                         END;
                     ELSE
                         BEGIN
                             UPDATE CandidatePortal
                               SET
                                   PortalName = @PortalName ,
                                   PortalNameID = @PortalNameID
                             WHERE CandidateID = @CandidateID;
                             UPDATE CandidateMaster
                               SET
                                   CompanyID = @PortalNameID
                             WHERE CandidateID = @CandidateID;
                         END;
                 END;
         END TRY
         BEGIN CATCH
             EXEC dbo.Usperrorhandling;
         END CATCH;
     END;

GO

