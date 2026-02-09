

CREATE PROCEDURE [USP_SC_IU_RequirementUpdateClient]
-- =============================================
-- Author		: Sunil Patel
-- Create date	: 18th April 2022
-- Description	: Insert/update RequirementUpdateClient
-- Parameters	: Exec [usp_IU_RequirementUpdateClient]  null, 28319
-- =============================================
@RequirementUpdateClientText VARCHAR(MAX) = NULL,
@RequirementID               INT          = 0,
@CompanyID                   INT          = 0
AS
     BEGIN
         BEGIN TRY
             SET NOCOUNT ON;
             IF @RequirementUpdateClientText IS NOT NULL
                AND @RequirementUpdateClientText <> ''
                 BEGIN
                     IF NOT EXISTS
                     (
                         SELECT 1
                         FROM RequirementUpdateClient WITH (NOLOCK)
                         WHERE RequirementID = @RequirementID
                     )
                         BEGIN
                             INSERT INTO RequirementUpdateClient
                             (RequirementUpdateClientText,
                              RequirementID,
                              CompanyID
                             )
                             VALUES
                             (@RequirementUpdateClientText,
                              @RequirementID,
                              @CompanyID
                             );
                         END;
                     ELSE
                         BEGIN
                             UPDATE RequirementUpdateClient
                               SET
                                   RequirementUpdateClientText = @RequirementUpdateClientText,
                                   CompanyID = @CompanyID
                             WHERE RequirementID = @RequirementID;
                         END;
                 END;
             ELSE
                 BEGIN
                     DELETE FROM RequirementUpdateClient
                     WHERE RequirementID = @RequirementID;
                 END;
         END TRY
         BEGIN CATCH
             EXEC dbo.uspErrorHandling;
         END CATCH;
     END;

GO

