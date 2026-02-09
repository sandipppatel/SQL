
-- =============================================
-- Author:		Haresh Kyada
-- Create date: 30/04/2018
-- Description: update Actual Requirement
-- Parameters	:	
-- =============================================
CREATE PROCEDURE [Usp_U_ActualRequirement] @RequirementID     INT          = 0,
                                                @ActualRequirement VARCHAR(MAX) = NULL
AS
     BEGIN
         BEGIN TRY
             SET NOCOUNT ON;
             DECLARE @IsUpdated INT= 0;
             SET @IsUpdated =
             (
                 SELECT COUNT(1)
                 FROM RequirementMaster
                 WHERE RequirementID = @RequirementID
                       AND ActualRequirement IS NULL
                       AND @ActualRequirement IS NOT NULL
             );
             UPDATE RequirementMaster
               SET
                   ActualRequirement = @ActualRequirement
             WHERE RequirementID = @RequirementID;
             IF @IsUpdated = 1
                 BEGIN
                     IF EXISTS
                     (
                         SELECT 1
                         FROM ClientMaster CM WITH (NOLOCK)
                              INNER JOIN RequirementMaster RM WITH (NOLOCK) ON CM.ClientID = RM.ClientID
                         WHERE CM.ClientID = 201
                               AND RM.RequirementID = @RequirementID
                     ) --only for ITCS4
                         BEGIN
                             EXEC usp_IU_ClientPartnerEmail
                                  @RequirementID = @RequirementID;
                         END;
                 END;
             SELECT @RequirementID;
         END TRY
         BEGIN CATCH
             EXEC dbo.uspErrorHandling;
         END CATCH;
     END;

GO

