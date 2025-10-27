CREATE PROCEDURE sp_CadastraNotas
	(
		@MATRICULA INT,
		@CURSO CHAR(3),
		@MATERIA CHAR(3),
		@PERLETIVO CHAR(4),
		@NOTA FLOAT,
		@FALTA INT,
		@BIMESTRE INT
	)
	AS
BEGIN

		IF @BIMESTRE = 1
		    BEGIN

                UPDATE MATRICULA
                SET N1 = @NOTA,
                    F1 = @FALTA,
                    TOTALPONTOS = @NOTA,
                    TOTALFALTAS = @FALTA,
                    MEDIA = @NOTA
                WHERE MATRICULA = @MATRICULA
                    AND CURSO = @CURSO
                    AND MATERIA = @MATERIA
                    AND PERLETIVO = @PERLETIVO;
		    END

        ELSE 
        
        IF @BIMESTRE = 2
            BEGIN

                UPDATE MATRICULA
                SET N2 = @NOTA,
                    F2 = @FALTA,
                    TOTALPONTOS = @NOTA + N1,
                    TOTALFALTAS = @FALTA + F1,
                    MEDIA = (@NOTA + N1) / 2
                WHERE MATRICULA = @MATRICULA
                    AND CURSO = @CURSO
                    AND MATERIA = @MATERIA
                    AND PERLETIVO = @PERLETIVO;
            END

        ELSE 
        
        IF @BIMESTRE = 3
            BEGIN

                UPDATE MATRICULA
                SET N3 = @NOTA,
                    F3 = @FALTA,
                    TOTALPONTOS = @NOTA + N1 + N2,
                    TOTALFALTAS = @FALTA + F1 + F2,
                    MEDIA = (@NOTA + N1 + N2) / 3
                WHERE MATRICULA = @MATRICULA
                    AND CURSO = @CURSO
                    AND MATERIA = @MATERIA
                    AND PERLETIVO = @PERLETIVO;
            END

        ELSE 
        
        IF @BIMESTRE = 4
            BEGIN

                DECLARE @RESULTADO VARCHAR(50),
                        @FREQUENCIA FLOAT,
                        @MEDIAFINAL FLOAT,
                        @CARGAHORA INT 
                
                SET @CARGAHORA = (
                    SELECT CARGAHORARIA FROM MATERIAS 
                    WHERE       SIGLA = @MATERIA
                            AND CURSO = @CURSO)

                UPDATE MATRICULA
                SET N4 = @NOTA,
                    F4 = @FALTA,
                    TOTALPONTOS = @NOTA + N1 + N2 + N3,
                    TOTALFALTAS = @FALTA + F1 + F2 + F3,
                    MEDIA = (@NOTA + N1 + N2 + N3) / 4
                WHERE MATRICULA = @MATRICULA
                    AND CURSO = @CURSO
                    AND MATERIA = @MATERIA
                    AND PERLETIVO = @PERLETIVO;


            END
            

		SELECT * FROM MATRICULA	WHERE MATRICULA = @MATRICULA
END

EXEC sp_CadastraNotas @MATRICULA = 1,      -- int
                      @CURSO = 'ENG',      -- char(3)
                      @MATERIA = 'BDA',    -- char(3)
                      @PERLETIVO = '2025', -- char(4)
                      @NOTA = 7.0,         -- float
                      @FALTA = 2,
                      @BIMESTRE = 1      -- int

CREATE OR ALTER PROCEDURE sp_CadastraNotas
(
    @MATRICULA INT,
    @CURSO CHAR(3),
    @MATERIA CHAR(3),
    @PERLETIVO CHAR(4),
    @NOTA FLOAT,
    @FALTA INT,
    @BIMESTRE INT,
    @NOTAEXAME FLOAT = NULL -- opcional, só usado se o aluno for para exame
)
AS
BEGIN
    IF @BIMESTRE = 1
        BEGIN
            UPDATE MATRICULA
            SET N1 = @NOTA,
                F1 = @FALTA,
                TOTALPONTOS = @NOTA,
                TOTALFALTAS = @FALTA,
                MEDIA = @NOTA
            WHERE MATRICULA = @MATRICULA
              AND CURSO = @CURSO
              AND MATERIA = @MATERIA
              AND PERLETIVO = @PERLETIVO;
        END

    ELSE IF @BIMESTRE = 2
        BEGIN
            UPDATE MATRICULA
            SET N2 = @NOTA,
                F2 = @FALTA,
                TOTALPONTOS = @NOTA + N1,
                TOTALFALTAS = @FALTA + F1,
                MEDIA = (@NOTA + N1) / 2
            WHERE MATRICULA = @MATRICULA
              AND CURSO = @CURSO
              AND MATERIA = @MATERIA
              AND PERLETIVO = @PERLETIVO;
        END

    ELSE IF @BIMESTRE = 3
        BEGIN
            UPDATE MATRICULA
            SET N3 = @NOTA,
                F3 = @FALTA,
                TOTALPONTOS = @NOTA + N1 + N2,
                TOTALFALTAS = @FALTA + F1 + F2,
                MEDIA = (@NOTA + N1 + N2) / 3
            WHERE MATRICULA = @MATRICULA
              AND CURSO = @CURSO
              AND MATERIA = @MATERIA
              AND PERLETIVO = @PERLETIVO;
        END

    ELSE IF @BIMESTRE = 4
        BEGIN
            DECLARE @RESULTADO VARCHAR(20),
                    @FREQUENCIA FLOAT,
                    @MEDIAFINAL FLOAT,
                    @CARGAHORA INT,
                    @TOTALFALTAS INT,
                    @MEDIA FLOAT

            -- Pega a carga horária da matéria
            SET @CARGAHORA = (
                SELECT CARGAHORARIA FROM MATERIAS 
                WHERE SIGLA = @MATERIA AND CURSO = @CURSO
            );

            -- Atualiza notas e faltas
            UPDATE MATRICULA
            SET N4 = @NOTA,
                F4 = @FALTA,
                TOTALPONTOS = @NOTA + N1 + N2 + N3,
                TOTALFALTAS = @FALTA + F1 + F2 + F3,
                MEDIA = (@NOTA + N1 + N2 + N3) / 4
            WHERE MATRICULA = @MATRICULA
              AND CURSO = @CURSO
              AND MATERIA = @MATERIA
              AND PERLETIVO = @PERLETIVO;

            -- Calcula frequência
            SELECT @TOTALFALTAS = TOTALFALTAS,
                   @MEDIA = MEDIA
            FROM MATRICULA
            WHERE MATRICULA = @MATRICULA
              AND CURSO = @CURSO
              AND MATERIA = @MATERIA
              AND PERLETIVO = @PERLETIVO;

            SET @FREQUENCIA = 100 - ((@TOTALFALTAS * 100.0) / @CARGAHORA);

            -- Lógica de resultado
            IF @MEDIA >= 7 AND @FREQUENCIA >= 75
                SET @RESULTADO = 'APROVADO';

            ELSE IF @MEDIA >= 4 AND @MEDIA < 7 AND @FREQUENCIA >= 75
                BEGIN
                    -- precisa fazer exame
                    IF @NOTAEXAME IS NULL
                        SET @RESULTADO = 'EXAME';
                    ELSE
                        BEGIN
                            SET @MEDIAFINAL = (@MEDIA + @NOTAEXAME) / 2;

                            IF @MEDIAFINAL >= 5
                                SET @RESULTADO = 'APROVADO EXAME';
                            ELSE
                                SET @RESULTADO = 'REPROVADO EXAME';
                        END
                END
            ELSE
                SET @RESULTADO = 'REPROVADO';

            -- Atualiza resultado e frequência
            UPDATE MATRICULA
            SET PERCFREQ = @FREQUENCIA,
                RESULTADO = @RESULTADO,
                MEDIAFINAL = ISNULL(@MEDIAFINAL, @MEDIA),
                NOTAEXAME = @NOTAEXAME
            WHERE MATRICULA = @MATRICULA
              AND CURSO = @CURSO
              AND MATERIA = @MATERIA
              AND PERLETIVO = @PERLETIVO;
        END

    -- Mostra o registro atualizado
    SELECT * FROM MATRICULA
    WHERE MATRICULA = @MATRICULA
      AND CURSO = @CURSO
      AND MATERIA = @MATERIA
      AND PERLETIVO = @PERLETIVO;
END;
